import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/parent_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final parentSearchQueryProvider = StateProvider<String>((ref) => '');

final parentListProvider =
    AsyncNotifierProvider<ParentListNotifier, List<ParentEntity>>(
      ParentListNotifier.new,
    );

class ParentListNotifier extends AsyncNotifier<List<ParentEntity>> {
  @override
  Future<List<ParentEntity>> build() => _fetch();

  Future<List<ParentEntity>> _fetch() async {
    final repo = ref.read(parentRepositoryProvider);
    final query = ref.read(parentSearchQueryProvider);
    return repo.getParents(schoolId: ref.read(currentSchoolIdProvider), query: query);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setSearchQuery(String query) async {
    ref.read(parentSearchQueryProvider.notifier).state = query;
    await refresh();
  }

  /// Mirrors a login enable/disable (done via the `setUserDisabled` Cloud
  /// Function) into this parent record's own `isActive` flag.
  Future<void> setActive(ParentEntity parent, bool isActive) async {
    final repo = ref.read(parentRepositoryProvider);
    await repo.updateParent(parent.copyWith(isActive: isActive));
    await refresh();
  }
}
