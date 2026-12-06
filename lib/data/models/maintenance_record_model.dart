import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/maintenance_record_entity.dart';

/// Firestore / JSON serialization support for [MaintenanceRecordEntity].
class MaintenanceRecordModel extends MaintenanceRecordEntity {
  const MaintenanceRecordModel({
    required super.id,
    required super.schoolId,
    required super.busId,
    required super.busNumber,
    required super.serviceDate,
    required super.serviceType,
    required super.cost,
    required super.servicedBy,
    super.description,
    super.nextServiceDue,
    super.metadata = const {},
  });

  factory MaintenanceRecordModel.fromEntity(MaintenanceRecordEntity entity) {
    return MaintenanceRecordModel(
      id: entity.id,
      schoolId: entity.schoolId,
      busId: entity.busId,
      busNumber: entity.busNumber,
      serviceDate: entity.serviceDate,
      serviceType: entity.serviceType,
      cost: entity.cost,
      servicedBy: entity.servicedBy,
      description: entity.description,
      nextServiceDue: entity.nextServiceDue,
      metadata: entity.metadata,
    );
  }

  factory MaintenanceRecordModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceRecordModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      busId: json['busId'] as String? ?? '',
      busNumber: json['busNumber'] as String? ?? '',
      serviceDate:
          ModelSerialization.parseDateTime(json['serviceDate']) ??
          DateTime.now(),
      serviceType: json['serviceType'] as String? ?? '',
      cost: (json['cost'] as num?)?.toDouble() ?? 0,
      servicedBy: json['servicedBy'] as String? ?? '',
      description: json['description'] as String?,
      nextServiceDue: ModelSerialization.parseDateTime(
        json['nextServiceDue'],
      ),
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory MaintenanceRecordModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return MaintenanceRecordModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'busId': busId,
      'busNumber': busNumber,
      'serviceDate': ModelSerialization.toFirestoreDateTime(serviceDate),
      'serviceType': serviceType,
      'cost': cost,
      'servicedBy': servicedBy,
      'description': description,
      'nextServiceDue': ModelSerialization.toFirestoreDateTime(
        nextServiceDue,
      ),
      'metadata': metadata,
    };
  }
}
