import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:edu_connect/presentation/screens/superadmin/school_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SchoolsScreen extends ConsumerStatefulWidget {
  const SchoolsScreen({super.key});

  @override
  ConsumerState<SchoolsScreen> createState() => _SchoolsScreenState();
}

class _SchoolsScreenState extends ConsumerState<SchoolsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final schoolsAsync = ref.watch(schoolsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schools'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search schools…',
                prefixIcon: Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/super-admin/schools/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add School'),
      ),
      body: schoolsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load schools',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(schoolsListProvider.notifier).refresh(),
        ),
        data: (schools) {
          final filtered = _query.isEmpty
              ? schools
              : schools
                    .where((s) => s.name.toLowerCase().contains(_query))
                    .toList();

          if (filtered.isEmpty) {
            return const EmptyState(
              icon: Icons.apartment_outlined,
              title: 'No schools found',
              message: 'Try a different search, or add a new school.',
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(schoolsListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final school = filtered[index];
                return SchoolTile(
                  school: school,
                  onToggleActive: (value) => ref
                      .read(schoolsListProvider.notifier)
                      .setActive(school.id, value),
                  onTap: () => context.go(
                    '/super-admin/schools/detail',
                    extra: school,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
