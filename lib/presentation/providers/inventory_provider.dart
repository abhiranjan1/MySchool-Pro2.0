import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/inventory_item_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final inventoryItemListProvider =
    AsyncNotifierProvider<InventoryItemListNotifier, List<InventoryItemEntity>>(
      InventoryItemListNotifier.new,
    );

class InventoryItemListNotifier
    extends AsyncNotifier<List<InventoryItemEntity>> {
  @override
  Future<List<InventoryItemEntity>> build() => _fetch();

  Future<List<InventoryItemEntity>> _fetch() async {
    final repo = ref.read(inventoryRepositoryProvider);
    return repo.getItems(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addItem(InventoryItemEntity item) async {
    final repo = ref.read(inventoryRepositoryProvider);
    await repo.createItem(item);
    await refresh();
  }

  Future<void> editItem(InventoryItemEntity item) async {
    final repo = ref.read(inventoryRepositoryProvider);
    await repo.updateItem(item);
    await refresh();
  }

  Future<void> removeItem(String itemId) async {
    final repo = ref.read(inventoryRepositoryProvider);
    await repo.deleteItem(itemId);
    await refresh();
  }
}
