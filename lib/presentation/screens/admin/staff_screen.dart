import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/staff_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});

  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen> {
  String _roleFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final staffAsync = ref.watch(staffListProvider);

    return staffAsync.when(
      loading: () => const ShimmerList(itemCount: 5),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load staff',
        message: '$err',
      ),
      data: (staff) {
        if (staff.isEmpty) {
          return const EmptyState(
            icon: Icons.badge,
            title: 'No staff records yet',
            message: 'Add non-teaching staff to see them here.',
          );
        }

        final roles = ['All', ...staff.map((s) => s.role).toSet()];
        final filtered = _roleFilter == 'All'
            ? staff
            : staff.where((s) => s.role == _roleFilter).toList();
        final activeCount = staff
            .where((s) => s.isActive && !s.isOnLeave)
            .length;
        final onLeaveCount = staff.where((s) => s.isOnLeave).length;

        return RefreshIndicator(
          onRefresh: () => ref.read(staffListProvider.notifier).refresh(),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Active',
                        value: '$activeCount',
                        icon: Icons.person,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'On Leave',
                        value: '$onLeaveCount',
                        icon: Icons.beach_access,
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
                  itemCount: roles.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final role = roles.elementAt(i);
                    final selected = role == _roleFilter;
                    return FilterChip(
                      label: Text(role),
                      selected: selected,
                      onSelected: (_) => setState(() => _roleFilter = role),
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
                    final s = filtered[i];
                    final onLeave = s.isOnLeave;
                    final statusLabel = onLeave
                        ? 'On Leave'
                        : (s.isActive ? 'Active' : 'Inactive');
                    return GlassCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: AppColors.secondary.withValues(
                            alpha: 0.12,
                          ),
                          child: Text(
                            s.name.isNotEmpty ? s.name[0] : '?',
                            style: const TextStyle(color: AppColors.secondary),
                          ),
                        ),
                        title: Text(s.name),
                        subtitle: Text(s.role),
                        trailing: Chip(
                          label: Text(
                            statusLabel,
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: onLeave
                              ? AppColors.warning.withValues(alpha: 0.12)
                              : AppColors.success.withValues(alpha: 0.12),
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
    );
  }
}
