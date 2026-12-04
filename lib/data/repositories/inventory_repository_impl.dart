import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/inventory_item_model.dart';
import 'package:edu_connect/domain/entities/inventory_item_entity.dart';
import 'package:edu_connect/domain/repositories/inventory_repository.dart';

/// Firestore-backed inventory repository with demo-mode fallback.
class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily (not in the constructor) so that merely
  // constructing this repository - which Riverpod does eagerly for
  // its provider, even while the app only ever runs in demo mode -
  // never touches Firebase. See FirebaseAuthRemoteDataSource for the
  // same fix applied to auth.
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.inventory);

  @override
  Future<List<InventoryItemEntity>> getItems({
    required String schoolId,
    String? category,
  }) async {
    if (_useDemoMode) {
      var results = MockData.inventoryItems
          .where((i) => i.schoolId == schoolId)
          .toList();
      if (category != null) {
        results = results.where((i) => i.category == category).toList();
      }
      return results;
    }

    Query<Map<String, dynamic>> query = _collection.where(
      'schoolId',
      isEqualTo: schoolId,
    );
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    final snapshot = await query.orderBy('name').get();
    return snapshot.docs.map(InventoryItemModel.fromFirestore).toList();
  }

  @override
  Future<InventoryItemEntity> createItem(InventoryItemEntity item) async {
    if (_useDemoMode) {
      final model = InventoryItemModel.fromEntity(item);
      MockData.inventoryItems.add(model);
      return model;
    }
    final model = InventoryItemModel.fromEntity(item);
    final docRef = item.id.isEmpty
        ? _collection.doc()
        : _collection.doc(item.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return InventoryItemModel.fromFirestore(created);
  }

  @override
  Future<InventoryItemEntity> updateItem(InventoryItemEntity item) async {
    if (_useDemoMode) {
      final index = MockData.inventoryItems.indexWhere((i) => i.id == item.id);
      if (index == -1) throw StateError('Item not found: ${item.id}');
      final model = InventoryItemModel.fromEntity(item);
      MockData.inventoryItems[index] = model;
      return model;
    }
    final model = InventoryItemModel.fromEntity(item);
    await _collection.doc(item.id).update(model.toFirestore());
    final updated = await _collection.doc(item.id).get();
    return InventoryItemModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteItem(String itemId) async {
    if (_useDemoMode) {
      MockData.inventoryItems.removeWhere((i) => i.id == itemId);
      return;
    }
    await _collection.doc(itemId).delete();
  }
}
