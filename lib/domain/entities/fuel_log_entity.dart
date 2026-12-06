/// A single fuel fill-up record for a transport vehicle.
class FuelLogEntity {
  const FuelLogEntity({
    required this.id,
    required this.schoolId,
    required this.busId,
    required this.busNumber,
    required this.date,
    required this.liters,
    required this.costPerLiter,
    required this.odometerReading,
    required this.filledBy,
    this.notes,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String busId;
  final String busNumber;
  final DateTime date;
  final double liters;
  final double costPerLiter;
  final int odometerReading;
  final String filledBy;
  final String? notes;
  final Map<String, dynamic> metadata;

  double get totalCost => liters * costPerLiter;

  FuelLogEntity copyWith({
    String? id,
    String? schoolId,
    String? busId,
    String? busNumber,
    DateTime? date,
    double? liters,
    double? costPerLiter,
    int? odometerReading,
    String? filledBy,
    String? notes,
    Map<String, dynamic>? metadata,
  }) {
    return FuelLogEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      busId: busId ?? this.busId,
      busNumber: busNumber ?? this.busNumber,
      date: date ?? this.date,
      liters: liters ?? this.liters,
      costPerLiter: costPerLiter ?? this.costPerLiter,
      odometerReading: odometerReading ?? this.odometerReading,
      filledBy: filledBy ?? this.filledBy,
      notes: notes ?? this.notes,
      metadata: metadata ?? this.metadata,
    );
  }
}
