import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/bus_model.dart';
import 'package:edu_connect/data/models/fuel_log_model.dart';
import 'package:edu_connect/data/models/maintenance_record_model.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/domain/entities/bus_location_entity.dart';
import 'package:edu_connect/domain/entities/fuel_log_entity.dart';
import 'package:edu_connect/domain/entities/maintenance_record_entity.dart';
import 'package:edu_connect/domain/repositories/transport_repository.dart';

/// Firestore-backed transport repository with demo-mode fallback.
class TransportRepositoryImpl implements TransportRepository {
  TransportRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily (not in the constructor) so that merely
  // constructing this repository - which Riverpod does eagerly for
  // its provider, even while the app only ever runs in demo mode -
  // never touches Firebase. See FirebaseAuthRemoteDataSource for the
  // same fix applied to auth.
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.buses);

  CollectionReference<Map<String, dynamic>> get _fuelLogsCollection =>
      _firestore.collection(FirestoreCollections.fuelLogs);

  CollectionReference<Map<String, dynamic>> get _maintenanceCollection =>
      _firestore.collection(FirestoreCollections.maintenanceRecords);

  @override
  Future<List<BusEntity>> getBuses({required String schoolId}) async {
    if (_useDemoMode) {
      return MockData.buses.where((b) => b.schoolId == schoolId).toList();
    }
    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('number')
        .get();
    return snapshot.docs.map(BusModel.fromFirestore).toList();
  }

  @override
  Future<BusEntity?> getBusById(String busId) async {
    if (_useDemoMode) {
      try {
        return MockData.buses.firstWhere((b) => b.id == busId);
      } on StateError {
        return null;
      }
    }
    final doc = await _collection.doc(busId).get();
    if (!doc.exists) return null;
    return BusModel.fromFirestore(doc);
  }

  @override
  Future<BusEntity> createBus(BusEntity bus) async {
    if (_useDemoMode) {
      final model = BusModel.fromEntity(bus);
      MockData.buses.add(model);
      return model;
    }
    final model = BusModel.fromEntity(bus);
    final docRef = bus.id.isEmpty ? _collection.doc() : _collection.doc(bus.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return BusModel.fromFirestore(created);
  }

  @override
  Future<BusEntity> updateBus(BusEntity bus) async {
    if (_useDemoMode) {
      final index = MockData.buses.indexWhere((b) => b.id == bus.id);
      if (index == -1) throw StateError('Bus not found: ${bus.id}');
      final model = BusModel.fromEntity(bus);
      MockData.buses[index] = model;
      return model;
    }
    final model = BusModel.fromEntity(bus);
    await _collection.doc(bus.id).update(model.toFirestore());
    final updated = await _collection.doc(bus.id).get();
    return BusModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteBus(String busId) async {
    if (_useDemoMode) {
      MockData.buses.removeWhere((b) => b.id == busId);
      return;
    }
    await _collection.doc(busId).delete();
  }

  @override
  Future<String?> getBusIdForStudent(String studentId) async {
    // Demo-only lookup: this app has no student→bus assignment field (or
    // backing Firestore schema) yet, so production mode has nothing to read
    // until that's added alongside real fleet GPS.
    if (!_useDemoMode) return null;
    return MockData.studentBusAssignments[studentId];
  }

  // Shared across every instance so every open screen tracking the same bus
  // sees the same simulated position, and so the driver timer runs once.
  static final Map<String, BusLocationEntity> _demoLocations = {};
  static final StreamController<String> _demoBus =
      StreamController<String>.broadcast();
  static Timer? _ticker;
  static int _activeWatchers = 0;
  static final _random = Random();

  static const _stopsByBus = <String, List<String>>{
    'bus_001': [
      'School Gate',
      'Kothrud Depot',
      'Paud Road',
      'Karve Nagar',
      'Home Stop',
    ],
    'bus_002': ['School Gate', 'Baner Road', 'Pashan', 'Sus Road', 'Home Stop'],
    'bus_003': [
      'School Gate',
      'Wakad Bridge',
      'Hinjewadi Phase 1',
      'Tathawade',
      'Home Stop',
    ],
    'bus_004': [
      'School Gate',
      'Hinjewadi Phase 2',
      'Marunji',
      'Maan',
      'Home Stop',
    ],
  };

  List<String> _stopsFor(String busId) =>
      _stopsByBus[busId] ?? const ['School Gate', 'En Route', 'Home Stop'];

  void _ensureTickerRunning() {
    _ticker ??= Timer.periodic(const Duration(seconds: 4), (_) {
      if (_demoLocations.isEmpty) return;
      for (final busId in _demoLocations.keys.toList()) {
        final current = _demoLocations[busId]!;
        if (current.hasArrived) continue;

        final nextProgress =
            current.progressToNextStop + 0.12 + _random.nextDouble() * 0.08;
        if (nextProgress >= 1.0) {
          final arrivedIndex = current.currentStopIndex + 1;
          _demoLocations[busId] = BusLocationEntity(
            busId: busId,
            stops: current.stops,
            currentStopIndex: arrivedIndex,
            progressToNextStop: 0,
            etaMinutesToNextStop: arrivedIndex + 1 < current.stops.length
                ? 6
                : 0,
            updatedAt: DateTime.now(),
          );
        } else {
          final remainingEta = ((1 - nextProgress) * 7).ceil();
          _demoLocations[busId] = BusLocationEntity(
            busId: busId,
            stops: current.stops,
            currentStopIndex: current.currentStopIndex,
            progressToNextStop: nextProgress,
            etaMinutesToNextStop: remainingEta,
            updatedAt: DateTime.now(),
          );
        }
        _demoBus.add(busId);
      }
    });
  }

  @override
  Stream<BusLocationEntity> watchBusLocation(String busId) {
    if (!_useDemoMode) {
      // No real fleet-GPS backend wired yet — see class doc on
      // BusLocationEntity for what plugging one in would look like.
      return const Stream.empty();
    }

    _demoLocations.putIfAbsent(
      busId,
      () => BusLocationEntity(
        busId: busId,
        stops: _stopsFor(busId),
        currentStopIndex: 0,
        progressToNextStop: 0.2,
        etaMinutesToNextStop: 6,
        updatedAt: DateTime.now(),
      ),
    );
    _ensureTickerRunning();
    _activeWatchers++;

    return Stream<void>.multi((controller) {
      controller.add(null);
      final sub = _demoBus.stream
          .where((updatedBusId) => updatedBusId == busId)
          .listen(controller.add);
      controller.onCancel = () {
        sub.cancel();
        _activeWatchers--;
        // Stop the shared ticker once nobody is watching any bus so demo
        // mode never leaves a periodic Timer running in the background
        // (this previously leaked forever — including across `flutter
        // test` runs, where a lingering Timer fails the test-framework's
        // post-test invariant check and can stall every later test case
        // in the same process).
        if (_activeWatchers <= 0) {
          _activeWatchers = 0;
          _ticker?.cancel();
          _ticker = null;
        }
      };
    }).map((_) => _demoLocations[busId]!);
  }

  @override
  Future<List<FuelLogEntity>> getFuelLogs({required String schoolId}) async {
    if (_useDemoMode) {
      final results = MockData.fuelLogs
          .where((f) => f.schoolId == schoolId)
          .toList();
      results.sort((a, b) => b.date.compareTo(a.date));
      return results;
    }

    final snapshot = await _fuelLogsCollection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map(FuelLogModel.fromFirestore).toList();
  }

  @override
  Future<FuelLogEntity> addFuelLog(FuelLogEntity log) async {
    if (_useDemoMode) {
      MockData.fuelLogs.add(log);
      return log;
    }

    final model = FuelLogModel.fromEntity(log);
    final docRef = log.id.isEmpty
        ? _fuelLogsCollection.doc()
        : _fuelLogsCollection.doc(log.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return FuelLogModel.fromFirestore(created);
  }

  @override
  Future<List<MaintenanceRecordEntity>> getMaintenanceRecords({
    required String schoolId,
  }) async {
    if (_useDemoMode) {
      final results = MockData.maintenanceRecords
          .where((m) => m.schoolId == schoolId)
          .toList();
      results.sort((a, b) => b.serviceDate.compareTo(a.serviceDate));
      return results;
    }

    final snapshot = await _maintenanceCollection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('serviceDate', descending: true)
        .get();
    return snapshot.docs.map(MaintenanceRecordModel.fromFirestore).toList();
  }

  @override
  Future<MaintenanceRecordEntity> addMaintenanceRecord(
    MaintenanceRecordEntity record,
  ) async {
    if (_useDemoMode) {
      MockData.maintenanceRecords.add(record);
      return record;
    }

    final model = MaintenanceRecordModel.fromEntity(record);
    final docRef = record.id.isEmpty
        ? _maintenanceCollection.doc()
        : _maintenanceCollection.doc(record.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return MaintenanceRecordModel.fromFirestore(created);
  }
}
