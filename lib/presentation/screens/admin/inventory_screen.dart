import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/inventory_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(inventoryItemListProvider);

    return itemsAsync.when(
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
            message: 'Add items to start tracking stock.',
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
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final item = filtered[i];
                    final color = _statusColor(item.status);
                    return GlassCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${item.category} · ${item.quantity} units',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(
                              item.status,
                              style: const TextStyle(fontSize: 11),
                            ),
                            backgroundColor: color.withValues(alpha: 0.12),
                            labelStyle: TextStyle(color: color),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
