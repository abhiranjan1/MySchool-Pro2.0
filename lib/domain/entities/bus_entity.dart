/// School transport bus, including its route and driver details.
class BusEntity {
  const BusEntity({
    required this.id,
    required this.schoolId,
    required this.number,
    required this.routeName,
    required this.driverName,
    required this.driverPhone,
    required this.capacity,
    required this.occupiedSeats,
    required this.status,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String number;
  final String routeName;
  final String driverName;
  final String driverPhone;
  final int capacity;
  final int occupiedSeats;
  final String status; // active, maintenance, inactive
  final Map<String, dynamic> metadata;

  bool get isActive => status == 'active';

  BusEntity copyWith({
    String? id,
    String? schoolId,
    String? number,
    String? routeName,
    String? driverName,
    String? driverPhone,
    int? capacity,
    int? occupiedSeats,
    String? status,
    Map<String, dynamic>? metadata,
  }) {
    return BusEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      number: number ?? this.number,
      routeName: routeName ?? this.routeName,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      capacity: capacity ?? this.capacity,
      occupiedSeats: occupiedSeats ?? this.occupiedSeats,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }
}
