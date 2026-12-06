import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/online_class_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final onlineClassListProvider =
    AsyncNotifierProvider<OnlineClassListNotifier, List<OnlineClassEntity>>(
      OnlineClassListNotifier.new,
    );

class OnlineClassListNotifier extends AsyncNotifier<List<OnlineClassEntity>> {
  @override
  Future<List<OnlineClassEntity>> build() => _fetch();

  Future<List<OnlineClassEntity>> _fetch() async {
    final repo = ref.read(onlineClassRepositoryProvider);
    return repo.getClassesByClass(
      schoolId: MockData.schoolId,
      classId: MockData.class10Id,
      sectionId: MockData.sectionAId,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addClass(OnlineClassEntity onlineClass) async {
    final repo = ref.read(onlineClassRepositoryProvider);
    await repo.createClass(onlineClass);
    await refresh();
  }

  Future<void> setStatus(String classId, OnlineClassStatus status) async {
    final repo = ref.read(onlineClassRepositoryProvider);
    final current = state.valueOrNull?.firstWhere((c) => c.id == classId);
    if (current == null) return;
    await repo.updateClass(current.copyWith(status: status));
    await refresh();
  }

  Future<void> deleteClass(String classId) async {
    final repo = ref.read(onlineClassRepositoryProvider);
    await repo.deleteClass(classId);
    await refresh();
  }
}
