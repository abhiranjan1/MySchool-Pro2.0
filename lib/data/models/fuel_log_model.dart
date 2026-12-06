import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/fuel_log_entity.dart';

/// Firestore / JSON serialization support for [FuelLogEntity].
class FuelLogModel extends FuelLogEntity {
  const FuelLogModel({
    required super.id,
    required super.schoolId,
    required super.busId,
    required super.busNumber,
    required super.date,
    required super.liters,
    required super.costPerLiter,
    required super.odometerReading,
    required super.filledBy,
    super.notes,
    super.metadata = const {},
  });

  factory FuelLogModel.fromEntity(FuelLogEntity entity) {
    return FuelLogModel(
      id: entity.id,
      schoolId: entity.schoolId,
      busId: entity.busId,
      busNumber: entity.busNumber,
      date: entity.date,
      liters: entity.liters,
      costPerLiter: entity.costPerLiter,
      odometerReading: entity.odometerReading,
      filledBy: entity.filledBy,
      notes: entity.notes,
      metadata: entity.metadata,
    );
  }

  factory FuelLogModel.fromJson(Map<String, dynamic> json) {
    return FuelLogModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      busId: json['busId'] as String? ?? '',
      busNumber: json['busNumber'] as String? ?? '',
      date: ModelSerialization.parseDateTime(json['date']) ?? DateTime.now(),
      liters: (json['liters'] as num?)?.toDouble() ?? 0,
      costPerLiter: (json['costPerLiter'] as num?)?.toDouble() ?? 0,
      odometerReading: (json['odometerReading'] as num?)?.toInt() ?? 0,
      filledBy: json['filledBy'] as String? ?? '',
      notes: json['notes'] as String?,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory FuelLogModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return FuelLogModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'busId': busId,
      'busNumber': busNumber,
      'date': ModelSerialization.toFirestoreDateTime(date),
      'liters': liters,
      'costPerLiter': costPerLiter,
      'odometerReading': odometerReading,
      'filledBy': filledBy,
      'notes': notes,
      'metadata': metadata,
    };
  }
}
