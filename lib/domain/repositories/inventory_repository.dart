import 'package:edu_connect/domain/entities/inventory_item_entity.dart';

/// Contract for inventory/asset tracking.
abstract class InventoryRepository {
  Future<List<InventoryItemEntity>> getItems({
    required String schoolId,
    String? category,
  });

  Future<InventoryItemEntity> createItem(InventoryItemEntity item);

  Future<InventoryItemEntity> updateItem(InventoryItemEntity item);

  Future<void> deleteItem(String itemId);
}
