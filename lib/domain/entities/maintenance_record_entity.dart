/// A single service/maintenance record for a transport vehicle.
class MaintenanceRecordEntity {
  const MaintenanceRecordEntity({
    required this.id,
    required this.schoolId,
    required this.busId,
    required this.busNumber,
    required this.serviceDate,
    required this.serviceType,
    required this.cost,
    required this.servicedBy,
    this.description,
    this.nextServiceDue,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String busId;
  final String busNumber;
  final DateTime serviceDate;
  final String serviceType;
  final double cost;
  final String servicedBy;
  final String? description;
  final DateTime? nextServiceDue;
  final Map<String, dynamic> metadata;

  bool get isDueSoon =>
      nextServiceDue != null &&
      nextServiceDue!.isBefore(DateTime.now().add(const Duration(days: 14)));

  MaintenanceRecordEntity copyWith({
    String? id,
    String? schoolId,
    String? busId,
    String? busNumber,
    DateTime? serviceDate,
    String? serviceType,
    double? cost,
    String? servicedBy,
    String? description,
    DateTime? nextServiceDue,
    Map<String, dynamic>? metadata,
  }) {
    return MaintenanceRecordEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      busId: busId ?? this.busId,
      busNumber: busNumber ?? this.busNumber,
      serviceDate: serviceDate ?? this.serviceDate,
      serviceType: serviceType ?? this.serviceType,
      cost: cost ?? this.cost,
      servicedBy: servicedBy ?? this.servicedBy,
      description: description ?? this.description,
      nextServiceDue: nextServiceDue ?? this.nextServiceDue,
      metadata: metadata ?? this.metadata,
    );
  }
}
