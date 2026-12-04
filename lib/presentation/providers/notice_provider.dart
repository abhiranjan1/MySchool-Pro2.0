import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final noticeTypeFilterProvider = StateProvider<NoticeType?>((ref) => null);

final noticeListProvider =
    AsyncNotifierProvider<NoticeListNotifier, List<NoticeEntity>>(
      NoticeListNotifier.new,
    );

class NoticeListNotifier extends AsyncNotifier<List<NoticeEntity>> {
  @override
  Future<List<NoticeEntity>> build() => _fetch();

  Future<List<NoticeEntity>> _fetch() async {
    final repo = ref.read(noticeRepositoryProvider);
    final type = ref.read(noticeTypeFilterProvider);

    return repo.getNotices(
      schoolId: MockData.schoolId,
      type: type,
      includeExpired: false,
      limit: 50,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setTypeFilter(NoticeType? type) async {
    ref.read(noticeTypeFilterProvider.notifier).state = type;
    await refresh();
  }
}
