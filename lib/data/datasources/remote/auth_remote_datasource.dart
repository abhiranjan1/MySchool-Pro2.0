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
    throw const AuthException(
      'OTP login requires platform verification setup.',
      code: 'otp-not-configured',
    );
  }

  @override
  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    throw const AuthException(
      'OTP verification requires platform verification setup.',
      code: 'otp-not-configured',
    );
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
