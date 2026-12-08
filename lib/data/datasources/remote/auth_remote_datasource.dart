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

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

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
    } catch (e) {
      final recovered = await _recoverSignedInUser(
        expectedEmail: email.trim(),
      );
      if (recovered != null) return recovered;
      rethrow;
    }
  }

  // Known firebase_auth web-interop bug (FlutterFire #10966 and related): on
  // some package versions, a sign-in call's own JS->Dart response parsing
  // throws a TypeError (e.g. casting the raw JS response to the generated
  // "PigeonUserDetails" pigeon class) *after* Firebase has already completed
  // the sign-in and updated its auth state. So this TypeError does not mean
  // the sign-in failed — it means only the success-value plumbing back to
  // the call failed. Recover by checking whether FirebaseAuth now has a
  // signed-in user (matching [expectedEmail], when given) instead of
  // surfacing a false failure to the caller.
  //
  // The state update that follows a successful JS-side sign-in isn't always
  // visible on `_auth.currentUser` in the very same microtask the catch
  // block runs in (there's a small propagation delay through the JS interop
  // bridge) — checking only once right away was why this previously still
  // required a second login attempt: the first attempt hit the catch block a
  // moment too early, found no current user yet, and surfaced a false
  // failure; by the time the user tried again, Firebase's own state had
  // already caught up, so the plain (non-buggy) path on the second attempt
  // succeeded. Poll briefly instead of checking only once.
  Future<UserModel?> _recoverSignedInUser({String? expectedEmail}) async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final current = _auth.currentUser;
      if (current != null &&
          (expectedEmail == null ||
              current.email?.toLowerCase() == expectedEmail.toLowerCase())) {
        try {
          return await _fetchUserProfile(current);
        } on AuthException {
          return null;
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    return null;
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
    } catch (e) {
      // Same recovery as signInWithEmail — signInWithCredential can hit the
      // identical interop bug.
      final recovered = await _recoverSignedInUser();
      if (recovered != null) {
        _pendingVerificationId = null;
        return recovered;
      }
      rethrow;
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
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthException(
        'No signed-in user to change the password for.',
        code: 'no-current-user',
      );
    }
    try {
      // Changing a password is a sensitive operation Firebase requires a
      // recent sign-in for — re-authenticating with the current password
      // right before the change satisfies that without forcing a full
      // sign-out/sign-in round trip.
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthException(
          'Current password is incorrect.',
          code: 'wrong-password',
        );
      }
      throw AuthException(
        e.message ?? 'Could not change password.',
        code: e.code,
      );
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
