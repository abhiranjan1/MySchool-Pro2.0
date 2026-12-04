/// A tracked inventory item (stationery, lab equipment, supplies, etc).
class InventoryItemEntity {
  const InventoryItemEntity({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.category,
    required this.quantity,
    required this.status,
    this.unit = 'units',
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String name;
  final String category;
  final int quantity;
  final String unit;
  final String status; // In Stock, Low Stock, Critical
  final Map<String, dynamic> metadata;

  InventoryItemEntity copyWith({
    String? id,
    String? schoolId,
    String? name,
    String? category,
    int? quantity,
    String? unit,
    String? status,
    Map<String, dynamic>? metadata,
  }) {
    return InventoryItemEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }
}
