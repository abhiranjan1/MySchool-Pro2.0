import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeworkStatusFilterProvider = StateProvider<HomeworkStatus?>(
  (ref) => null,
);

final homeworkListProvider =
    AsyncNotifierProvider<HomeworkListNotifier, List<HomeworkEntity>>(
      HomeworkListNotifier.new,
    );

class HomeworkListNotifier extends AsyncNotifier<List<HomeworkEntity>> {
  @override
  Future<List<HomeworkEntity>> build() => _fetch();

  Future<List<HomeworkEntity>> _fetch() async {
    final repo = ref.read(homeworkRepositoryProvider);
    final status = ref.read(homeworkStatusFilterProvider);

    return repo.getHomeworkByClass(
      schoolId: MockData.schoolId,
      classId: MockData.class10Id,
      sectionId: MockData.sectionAId,
      status: status,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setStatusFilter(HomeworkStatus? status) async {
    ref.read(homeworkStatusFilterProvider.notifier).state = status;
    await refresh();
  }
}
