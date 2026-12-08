import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/certificate_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final certificateListProvider =
    AsyncNotifierProvider<CertificateListNotifier, List<CertificateEntity>>(
      CertificateListNotifier.new,
    );

class CertificateListNotifier extends AsyncNotifier<List<CertificateEntity>> {
  @override
  Future<List<CertificateEntity>> build() => _fetch();

  Future<List<CertificateEntity>> _fetch() async {
    final repo = ref.read(certificateRepositoryProvider);
    return repo.getCertificates(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> generate(CertificateEntity certificate) async {
    final repo = ref.read(certificateRepositoryProvider);
    await repo.generateCertificate(certificate);
    await refresh();
  }
}
