import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/domain/entities/bus_location_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The bus id assigned to a given student, or null if none.
final busIdForStudentProvider = FutureProvider.family<String?, String>((
  ref,
  studentId,
) {
  final repo = ref.watch(transportRepositoryProvider);
  return repo.getBusIdForStudent(studentId);
});

/// Live position updates for one bus.
final busLocationProvider = StreamProvider.family<BusLocationEntity, String>((
  ref,
  busId,
) {
  final repo = ref.watch(transportRepositoryProvider);
  return repo.watchBusLocation(busId);
});

/// The [BusEntity] record (driver, route name, etc.) for one bus id.
final busByIdProvider = FutureProvider.family<BusEntity?, String>((ref, busId) {
  final repo = ref.watch(transportRepositoryProvider);
  return repo.getBusById(busId);
});
