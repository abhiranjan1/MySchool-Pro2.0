import 'package:edu_connect/domain/entities/bus_entity.dart';

/// Contract for transport fleet management.
abstract class TransportRepository {
  Future<List<BusEntity>> getBuses({required String schoolId});

  Future<BusEntity> createBus(BusEntity bus);

  Future<BusEntity> updateBus(BusEntity bus);

  Future<void> deleteBus(String busId);
}
