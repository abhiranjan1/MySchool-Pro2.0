import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/school_event_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final eventListProvider =
    AsyncNotifierProvider<EventListNotifier, List<SchoolEventEntity>>(
      EventListNotifier.new,
    );

class EventListNotifier extends AsyncNotifier<List<SchoolEventEntity>> {
  @override
  Future<List<SchoolEventEntity>> build() => _fetch();

  Future<List<SchoolEventEntity>> _fetch() async {
    final repo = ref.read(eventRepositoryProvider);
    return repo.getEvents(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }
}
