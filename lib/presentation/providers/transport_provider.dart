import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/domain/entities/fuel_log_entity.dart';
import 'package:edu_connect/domain/entities/maintenance_record_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final busListProvider = AsyncNotifierProvider<BusListNotifier, List<BusEntity>>(
  BusListNotifier.new,
);

class BusListNotifier extends AsyncNotifier<List<BusEntity>> {
  @override
  Future<List<BusEntity>> build() => _fetch();

  Future<List<BusEntity>> _fetch() async {
    final repo = ref.read(transportRepositoryProvider);
    return repo.getBuses(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addBus(BusEntity bus) async {
    final repo = ref.read(transportRepositoryProvider);
    await repo.createBus(bus);
    await refresh();
  }

  Future<void> editBus(BusEntity bus) async {
    final repo = ref.read(transportRepositoryProvider);
    await repo.updateBus(bus);
    await refresh();
  }

  Future<void> deleteBus(String busId) async {
    final repo = ref.read(transportRepositoryProvider);
    await repo.deleteBus(busId);
    await refresh();
  }
}

final fuelLogListProvider =
    AsyncNotifierProvider<FuelLogListNotifier, List<FuelLogEntity>>(
      FuelLogListNotifier.new,
    );

class FuelLogListNotifier extends AsyncNotifier<List<FuelLogEntity>> {
  @override
  Future<List<FuelLogEntity>> build() => _fetch();

  Future<List<FuelLogEntity>> _fetch() async {
    final repo = ref.read(transportRepositoryProvider);
    return repo.getFuelLogs(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addLog(FuelLogEntity log) async {
    final repo = ref.read(transportRepositoryProvider);
    await repo.addFuelLog(log);
    await refresh();
  }
}

final maintenanceRecordListProvider = AsyncNotifierProvider<
    MaintenanceRecordListNotifier, List<MaintenanceRecordEntity>>(
  MaintenanceRecordListNotifier.new,
);

class MaintenanceRecordListNotifier
    extends AsyncNotifier<List<MaintenanceRecordEntity>> {
  @override
  Future<List<MaintenanceRecordEntity>> build() => _fetch();

  Future<List<MaintenanceRecordEntity>> _fetch() async {
    final repo = ref.read(transportRepositoryProvider);
    return repo.getMaintenanceRecords(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addRecord(MaintenanceRecordEntity record) async {
    final repo = ref.read(transportRepositoryProvider);
    await repo.addMaintenanceRecord(record);
    await refresh();
  }
}
