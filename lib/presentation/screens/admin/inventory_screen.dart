import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/inventory_item_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/inventory_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _inventoryCategories = [
  'Stationery',
  'Lab Equipment',
  'Furniture',
  'Sports',
  'Electronics',
  'Other',
];

/// Low/Critical thresholds used to auto-derive an item's stock status from
/// its quantity, instead of relying on an admin to pick a matching status
/// label by hand (which could easily drift from the real quantity over
/// time as stock is adjusted).
String _statusForQuantity(int quantity) {
  if (quantity <= 0) return 'Critical';
  if (quantity < 10) return 'Low Stock';
  return 'In Stock';
}

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String _category = 'All';

  Color _statusColor(String status) => switch (status) {
    'In Stock' => AppColors.success,
    'Low Stock' => AppColors.warning,
    _ => AppColors.error,
  };

  void _showAddOrEditDialog(
    BuildContext context,
    WidgetRef ref, {
    InventoryItemEntity? existing,
  }) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final quantityController = TextEditingController(
      text: existing == null ? '' : '${existing.quantity}',
    );
    final unitController = TextEditingController(text: existing?.unit ?? 'units');
    String category = existing?.category ?? _inventoryCategories.first;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Item' : 'Edit Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Item Name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _inventoryCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDialogState(() => category = v ?? category),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Quantity'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: unitController,
                      decoration: const InputDecoration(labelText: 'Unit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final quantity = int.tryParse(quantityController.text.trim());
                final unit = unitController.text.trim();
                if (name.isEmpty || quantity == null || quantity < 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter an item name and a valid quantity (0 or more).',
                      ),
                    ),
                  );
                  return;
                }
                final notifier = ref.read(inventoryItemListProvider.notifier);
                if (existing == null) {
                  notifier.addItem(
                    InventoryItemEntity(
                      id: '',
                      schoolId: ref.read(currentSchoolIdProvider),
                      name: name,
                      category: category,
                      quantity: quantity,
                      unit: unit.isEmpty ? 'units' : unit,
                      status: _statusForQuantity(quantity),
                    ),
                  );
                } else {
                  notifier.editItem(
                    existing.copyWith(
                      name: name,
                      category: category,
                      quantity: quantity,
                      unit: unit.isEmpty ? 'units' : unit,
                      status: _statusForQuantity(quantity),
                    ),
                  );
                }
                Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(InventoryItemEntity item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this item?'),
        content: Text('"${item.name}" will be removed from inventory.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(inventoryItemListProvider.notifier).removeItem(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(inventoryItemListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOrEditDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: itemsAsync.when(
        loading: () => const ShimmerList(itemCount: 5),
        error: (err, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load inventory',
          message: '$err',
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.inventory_2,
              title: 'No inventory items yet',
              message: 'Tap "Add Item" to start tracking stock.',
            );
          }

          final categories = ['All', ...items.map((i) => i.category).toSet()];
          final filtered = _category == 'All'
              ? items
              : items.where((i) => i.category == _category).toList();
          final lowStockCount = items
              .where((i) => i.status == 'Low Stock' || i.status == 'Critical')
              .length;

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(inventoryItemListProvider.notifier).refresh(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Total Items',
                          value: '${items.length}',
                          icon: Icons.inventory_2,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Low Stock',
                          value: '$lowStockCount',
                          icon: Icons.warning_amber,
                          trendIsPositive: false,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final cat = categories.elementAt(i);
                      return FilterChip(
                        label: Text(cat),
                        selected: cat == _category,
                        onSelected: (_) => setState(() => _category = cat),
                        selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tap an item to edit it, or long-press to delete.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final item = filtered[i];
                      final color = _statusColor(item.status);
                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: EdgeInsets.zero,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _showAddOrEditDialog(
                            context,
                            ref,
                            existing: item,
                          ),
                          onLongPress: () => _confirmDelete(item),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${item.category} · ${item.quantity} ${item.unit}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    item.status,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  backgroundColor: color.withValues(
                                    alpha: 0.12,
                                  ),
                                  labelStyle: TextStyle(color: color),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                                  tooltip: 'Delete',
                                  onPressed: () => _confirmDelete(item),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
