import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/hostel_room_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final hostelRoomListProvider =
    AsyncNotifierProvider<HostelRoomListNotifier, List<HostelRoomEntity>>(
      HostelRoomListNotifier.new,
    );

class HostelRoomListNotifier extends AsyncNotifier<List<HostelRoomEntity>> {
  @override
  Future<List<HostelRoomEntity>> build() => _fetch();

  Future<List<HostelRoomEntity>> _fetch() async {
    final repo = ref.read(hostelRepositoryProvider);
    return repo.getRooms(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> allocate({
    required String roomId,
    required String studentId,
  }) async {
    final repo = ref.read(hostelRepositoryProvider);
    await repo.allocateStudent(roomId: roomId, studentId: studentId);
    await refresh();
  }
}
