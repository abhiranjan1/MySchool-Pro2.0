// One-off export of MockData into a single JSON file, keyed by Firestore
// collection name, so a Node admin-seed script can write it straight into
// real Firestore.
//
// Run with: flutter test test/export_mock_data_test.dart
// (plain `dart run` can't be used here — every *Model's toFirestore() method
// imports cloud_firestore, which transitively imports dart:ui, which only
// a Flutter host — including flutter test's host — provides.)
//
// Build-time utility, not shipped app code — safe to delete once the live
// project has been seeded.
import 'dart:convert';
import 'dart:io';

import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/exam_model.dart';
import 'package:edu_connect/data/models/expense_model.dart';
import 'package:edu_connect/data/models/fuel_log_model.dart';
import 'package:edu_connect/data/models/maintenance_record_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every *Model.toFirestore() returns the real write-path shape (what the
/// app itself would write), minus 'id' (Firestore uses the doc id) and with
/// DateTime fields already boxed as a Firestore Timestamp. Re-flatten
/// Timestamps to ISO8601 strings for plain JSON (checked by runtime-type
/// name rather than an import, so this file doesn't need to depend on
/// cloud_firestore itself), and add 'id' back so the Node seed script knows
/// which doc id to use.
Map<String, dynamic> _doc(String id, Map<String, dynamic> firestoreMap) {
  final out = <String, dynamic>{'id': id};
  firestoreMap.forEach((key, value) {
    if (value != null && value.runtimeType.toString() == 'Timestamp') {
      out[key] = (value as dynamic).toDate().toIso8601String();
    } else {
      out[key] = value;
    }
  });
  return out;
}

// toFirestore() is defined per-model (not on a shared interface), so this
// has to be called dynamically — every model in this codebase has one.
Map<String, dynamic> _m(dynamic model) => _doc(
  model.id as String,
  (model as dynamic).toFirestore() as Map<String, dynamic>,
);

void main() {
  test('export MockData to seed_data.json', () {
    final out = <String, dynamic>{};

    out[FirestoreCollections.schools] = MockData.schools.map(_m).toList();
    out[FirestoreCollections.students] = MockData.students.map(_m).toList();
    out[FirestoreCollections.teachers] = MockData.teachers.map(_m).toList();
    out[FirestoreCollections.parents] = MockData.parents.map(_m).toList();
    out[FirestoreCollections.staff] = MockData.staff.map(_m).toList();
    out[FirestoreCollections.fees] = MockData.fees.map(_m).toList();
    out[FirestoreCollections.homework] = MockData.homework.map(_m).toList();
    out[FirestoreCollections.studyMaterials] =
        MockData.studyMaterials.map(_m).toList();
    out[FirestoreCollections.onlineClasses] =
        MockData.onlineClasses.map(_m).toList();
    out[FirestoreCollections.notices] = MockData.notices.map(_m).toList();
    out[FirestoreCollections.exams] = MockData.exams
        .map((e) => _m(ExamModel.fromEntity(e)))
        .toList();
    out[FirestoreCollections.results] = MockData.examResults.map(_m).toList();
    out[FirestoreCollections.libraryBooks] =
        MockData.libraryBooks.map(_m).toList();
    out[FirestoreCollections.issuedBooks] =
        MockData.issuedBooks.map(_m).toList();
    out[FirestoreCollections.buses] = MockData.buses.map(_m).toList();
    out[FirestoreCollections.fuelLogs] = MockData.fuelLogs
        .map((e) => _m(FuelLogModel.fromEntity(e)))
        .toList();
    out[FirestoreCollections.maintenanceRecords] = MockData.maintenanceRecords
        .map((e) => _m(MaintenanceRecordModel.fromEntity(e)))
        .toList();
    out[FirestoreCollections.expenses] = MockData.expenses
        .map((e) => _m(ExpenseModel.fromEntity(e)))
        .toList();
    out[FirestoreCollections.events] = MockData.events.map(_m).toList();
    out[FirestoreCollections.hostelRooms] =
        MockData.hostelRooms.map(_m).toList();
    out[FirestoreCollections.inventory] =
        MockData.inventoryItems.map(_m).toList();
    out[FirestoreCollections.certificates] =
        MockData.certificates.map(_m).toList();
    out[FirestoreCollections.timetables] =
        MockData.timetableEntries.map(_m).toList();
    out[FirestoreCollections.chatRooms] = MockData.chatRooms.map(_m).toList();
    out[FirestoreCollections.messages] =
        MockData.chatMessages.map(_m).toList();

    // Attendance is generated per-date in MockData rather than stored as a
    // static list. Seed the last 5 school days so the Attendance screens
    // have something real to show immediately.
    final attendance = <dynamic>[];
    var day = DateTime.now();
    var seeded = 0;
    while (seeded < 5) {
      if (day.weekday != DateTime.sunday) {
        attendance.addAll(MockData.attendanceForDate(day).map(_m));
        seeded++;
      }
      day = day.subtract(const Duration(days: 1));
    }
    out[FirestoreCollections.attendance] = attendance;

    // Demo Auth accounts to create (Admin SDK, server-side): one per role,
    // same emails/passwords the demo-mode login screen already uses, so
    // "going live" doesn't change what anyone types in to sign in.
    out['_demoUsers'] = MockData.demoCredentials.entries.map((entry) {
      final user = MockData.userForEmail(entry.key);
      return {'password': entry.value, ..._m(user)};
    }).toList();

    final file = File('seed_data.json');
    file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(out));

    var totalDocs = 0;
    out.forEach((collection, docs) {
      final count = (docs as List).length;
      totalDocs += count;
      // ignore: avoid_print
      print('$collection: $count docs');
    });
    // ignore: avoid_print
    print('--- wrote seed_data.json ($totalDocs docs total) ---');

    expect(file.existsSync(), isTrue);
  });
}
