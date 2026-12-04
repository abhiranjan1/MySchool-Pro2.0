import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/domain/entities/bus_location_entity.dart';

/// Contract for transport fleet management.
abstract class TransportRepository {
  Future<List<BusEntity>> getBuses({required String schoolId});

  Future<BusEntity?> getBusById(String busId);

  Future<BusEntity> createBus(BusEntity bus);

  Future<BusEntity> updateBus(BusEntity bus);

  Future<void> deleteBus(String busId);

  /// Which bus serves this student's route, if any is assigned.
  Future<String?> getBusIdForStudent(String studentId);

  /// Live position updates for one bus (see [BusLocationEntity] for why this
  /// is stop-progress rather than GPS coordinates in demo mode).
  Stream<BusLocationEntity> watchBusLocation(String busId);
}
