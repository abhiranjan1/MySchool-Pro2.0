import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/certificate_model.dart';
import 'package:edu_connect/domain/entities/certificate_entity.dart';
import 'package:edu_connect/domain/repositories/certificate_repository.dart';

/// Firestore-backed certificate repository with demo-mode fallback.
class CertificateRepositoryImpl implements CertificateRepository {
  CertificateRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily (not in the constructor) so that merely
  // constructing this repository - which Riverpod does eagerly for
  // its provider, even while the app only ever runs in demo mode -
  // never touches Firebase. See FirebaseAuthRemoteDataSource for the
  // same fix applied to auth.
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.certificates);

  @override
  Future<List<CertificateEntity>> getCertificates({
    required String schoolId,
  }) async {
    if (_useDemoMode) {
      final results = MockData.certificates
          .where((c) => c.schoolId == schoolId)
          .toList();
      results.sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
      return results;
    }
    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('generatedAt', descending: true)
        .get();
    return snapshot.docs.map(CertificateModel.fromFirestore).toList();
  }

  @override
  Future<CertificateEntity> generateCertificate(
    CertificateEntity certificate,
  ) async {
    if (_useDemoMode) {
      final model = CertificateModel.fromEntity(certificate);
      MockData.certificates.add(model);
      return model;
    }
    final model = CertificateModel.fromEntity(certificate);
    final docRef = certificate.id.isEmpty
        ? _collection.doc()
        : _collection.doc(certificate.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return CertificateModel.fromFirestore(created);
  }
}
