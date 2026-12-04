import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';

class BusModel extends BusEntity {
  const BusModel({
    required super.id,
    required super.schoolId,
    required super.number,
    required super.routeName,
    required super.driverName,
    required super.driverPhone,
    required super.capacity,
    required super.occupiedSeats,
    required super.status,
    super.metadata = const {},
  });

  factory BusModel.fromEntity(BusEntity entity) {
    return BusModel(
      id: entity.id,
      schoolId: entity.schoolId,
      number: entity.number,
      routeName: entity.routeName,
      driverName: entity.driverName,
      driverPhone: entity.driverPhone,
      capacity: entity.capacity,
      occupiedSeats: entity.occupiedSeats,
      status: entity.status,
      metadata: entity.metadata,
    );
  }

  factory BusModel.fromJson(Map<String, dynamic> json) {
    return BusModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      number: json['number'] as String? ?? '',
      routeName: json['routeName'] as String? ?? '',
      driverName: json['driverName'] as String? ?? '',
      driverPhone: json['driverPhone'] as String? ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      occupiedSeats: (json['occupiedSeats'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'active',
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory BusModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return BusModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'number': number,
      'routeName': routeName,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'capacity': capacity,
      'occupiedSeats': occupiedSeats,
      'status': status,
      'metadata': metadata,
    };
  }
}
