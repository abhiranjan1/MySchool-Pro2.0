import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Thrown when authentication operations fail.
class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AuthException($code): $message';
}

/// Contract for remote authentication via Firebase.
abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> sendOtp({required String phone});

  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  });

  Future<void> signOut();

  Future<void> sendPasswordResetEmail({required String email});

  Future<UserModel?> getCurrentUser();

  Stream<UserModel?> authStateChanges();
}

/// Firebase Auth + Firestore implementation of [AuthRemoteDataSource].
///
/// Inject [FirebaseAuth] and [FirebaseFirestore] for testability. When Firebase
/// is not configured, callers should use demo mode via [AuthRepositoryImpl].
class FirebaseAuthRemoteDataSource implements AuthRemoteDataSource {
  FirebaseAuthRemoteDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _injectedAuth = firebaseAuth,
        _injectedFirestore = firestore;

  final FirebaseAuth? _injectedAuth;
  final FirebaseFirestore? _injectedFirestore;

  // Set by sendOtp's codeSent callback, consumed by verifyOtp. Phone-auth is
  // inherently a two-step flow (send → wait for the user to type the code →
  // verify), but AuthRepository's interface keeps the same Future-based
  // shape as email login, so the verificationId is threaded through here
  // instead of a parameter, scoped to this datasource instance (one per
  // AuthRepositoryImpl, created once by authRemoteDataSourceProvider — see
  // repository_providers.dart — so it survives across the two calls of a
  // single login attempt).
  String? _pendingVerificationId;

  // Populated by verificationCompleted on platforms that support SMS
  // auto-retrieval/instant validation (mainly Android). When that fires
  // before the user finishes typing the code, we sign in right away and
  // verifyOtp just returns this instead of asking Firebase to check a code
  // that was already consumed.
  UserModel? _autoVerifiedUser;

  // Resolved lazily (not in the constructor) so that merely constructing
  // this class — which Riverpod does eagerly for authRepositoryProvider,
  // even while the app is only ever used in demo mode — never touches
  // Firebase. Firebase.initializeApp() is optional/best-effort in main.dart
  // (no firebase_options.dart is configured for this demo project), so
  // FirebaseAuth.instance / FirebaseFirestore.instance throw
  // "[core/no-app] No Firebase App '[DEFAULT]' has been created" the
  // instant they're accessed. Demo-mode sign-in (AuthRepositoryImpl's
  // _demoLoginEmail / loginDemo paths) never calls any method on this
  // class, so deferring resolution here means demo login no longer
  // crashes with that error. Only a real (non-demo) sign-in attempt will
  // touch these getters, and by then Firebase is expected to be configured.
  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection(FirestoreCollections.users);

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthException('Sign-in failed: no user returned.');
      }
      return await _fetchUserProfile(firebaseUser);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Authentication failed.', code: e.code);
    }
  }

  @override
  Future<void> sendOtp({required String phone}) async {
    _pendingVerificationId = null;
    _autoVerifiedUser = null;

    final completer = Completer<void>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phone.trim(),
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Android-only instant verification / SMS auto-retrieval: a code
          // never needs to be typed. Sign in immediately and stash the
          // result so a verifyOtp call later just returns it.
          try {
            final result = await _auth.signInWithCredential(credential);
            final firebaseUser = result.user;
            if (firebaseUser != null) {
              _autoVerifiedUser = await _fetchUserProfile(firebaseUser);
            }
          } on FirebaseAuthException {
            // Fall through — the user can still enter the code manually if
            // auto sign-in failed for some reason.
          }
          if (!completer.isCompleted) completer.complete();
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!completer.isCompleted) {
            completer.completeError(
              AuthException(e.message ?? 'Phone verification failed.', code: e.code),
            );
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          _pendingVerificationId = verificationId;
          if (!completer.isCompleted) completer.complete();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Only keep this as a fallback if codeSent hasn't already set one.
          _pendingVerificationId ??= verificationId;
        },
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Failed to send OTP.', code: e.code);
    }

    return completer.future;
  }

  @override
  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final autoVerified = _autoVerifiedUser;
    if (autoVerified != null) {
      _autoVerifiedUser = null;
      return autoVerified;
    }

    final verificationId = _pendingVerificationId;
    if (verificationId == null) {
      throw const AuthException(
        'No OTP request in progress for this phone number. Request a new code.',
        code: 'no-pending-otp',
      );
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp.trim(),
      );
      final result = await _auth.signInWithCredential(credential);
      final firebaseUser = result.user;
      if (firebaseUser == null) {
        throw const AuthException('Sign-in failed: no user returned.');
      }
      _pendingVerificationId = null;
      return await _fetchUserProfile(firebaseUser);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Invalid OTP.', code: e.code);
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Password reset failed.', code: e.code);
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    try {
      return await _fetchUserProfile(firebaseUser);
    } on AuthException {
      return null;
    }
  }

  @override
  Stream<UserModel?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        return await _fetchUserProfile(firebaseUser);
      } on AuthException {
        return null;
      }
    });
  }

  Future<UserModel> _fetchUserProfile(User firebaseUser) async {
    final doc = await _usersCollection.doc(firebaseUser.uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromFirestore(doc);
    }

    return UserModel(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      phone: firebaseUser.phoneNumber,
      displayName: firebaseUser.displayName ?? 'User',
      role: UserRole.student,
      schoolId: '',
      photoUrl: firebaseUser.photoURL,
      isActive: true,
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
      lastLoginAt: firebaseUser.metadata.lastSignInTime,
    );
  }
}
