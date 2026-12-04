import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final busListProvider =
    AsyncNotifierProvider<BusListNotifier, List<BusEntity>>(
  BusListNotifier.new,
);

class BusListNotifier extends AsyncNotifier<List<BusEntity>> {
  @override
  Future<List<BusEntity>> build() => _fetch();

  Future<List<BusEntity>> _fetch() async {
    final repo = ref.read(transportRepositoryProvider);
    return repo.getBuses(schoolId: MockData.schoolId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }
}
