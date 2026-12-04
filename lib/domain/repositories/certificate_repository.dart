import 'package:edu_connect/domain/entities/certificate_entity.dart';

/// Contract for generated certificate records.
abstract class CertificateRepository {
  Future<List<CertificateEntity>> getCertificates({required String schoolId});

  Future<CertificateEntity> generateCertificate(CertificateEntity certificate);
}
