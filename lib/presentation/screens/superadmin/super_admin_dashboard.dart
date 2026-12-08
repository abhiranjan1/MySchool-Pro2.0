import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:edu_connect/presentation/screens/superadmin/school_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class SuperAdminDashboard extends ConsumerWidget {
  const SuperAdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolsAsync = ref.watch(schoolsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Platform Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(FontAwesomeIcons.rightFromBracket.data),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/super-admin/schools/new'),
        icon: const Icon(FontAwesomeIcons.plus.data),
        label: const Text('Add School'),
      ),
      body: schoolsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: FontAwesomeIcons.circleExclamation.data,
          title: 'Could not load schools',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(schoolsListProvider.notifier).refresh(),
        ),
        data: (schools) {
          final active = schools.where((s) => s.isActive).length;
          final suspended = schools.length - active;
          final expiringSoon = schools.where((s) => s.isExpiringSoon).length;

          return RefreshIndicator(
            onRefresh: () => ref.read(schoolsListProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Total Schools',
                        value: '${schools.length}',
                        icon: FontAwesomeIcons.city.data,
                        onTap: () => context.go('/super-admin/schools'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Active',
                        value: '$active',
                        icon: FontAwesomeIcons.circleCheck.data,
                        iconColor: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Suspended',
                        value: '$suspended',
                        icon: FontAwesomeIcons.ban.data,
                        iconColor: AppColors.error,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Expiring Soon',
                        value: '$expiringSoon',
                        icon: FontAwesomeIcons.clock.data,
                        iconColor: Colors.orange,
                        trend: expiringSoon > 0 ? 'Within 7 days' : null,
                        trendIsPositive: expiringSoon == 0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Schools',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () => context.go('/super-admin/schools'),
                      child: const Text('View all'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (schools.isEmpty)
                  const EmptyState(
                    icon: FontAwesomeIcons.city.data,
                    title: 'No schools yet',
                    message: 'Add your first school to get started.',
                  )
                else
                  ...schools
                      .take(5)
                      .map<Widget>(
                        (school) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SchoolTile(
                            school: school,
                            onToggleActive: (value) => ref
                                .read(schoolsListProvider.notifier)
                                .setActive(school.id, value),
                            onTap: () => context.go(
                              '/super-admin/schools/detail',
                              extra: school,
                            ),
                          ),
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
