import 'package:edu_connect/domain/entities/hostel_room_entity.dart';

/// Contract for hostel room and allocation management.
abstract class HostelRepository {
  Future<List<HostelRoomEntity>> getRooms({required String schoolId});

  Future<HostelRoomEntity> createRoom(HostelRoomEntity room);

  Future<HostelRoomEntity> updateRoom(HostelRoomEntity room);

  Future<HostelRoomEntity> allocateStudent({
    required String roomId,
    required String studentId,
  });

  Future<void> deleteRoom(String roomId);
}
