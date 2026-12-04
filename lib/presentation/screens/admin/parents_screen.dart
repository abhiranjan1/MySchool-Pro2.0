import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/parent_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ParentsScreen extends ConsumerStatefulWidget {
  const ParentsScreen({super.key});

  @override
  ConsumerState<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends ConsumerState<ParentsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _childLabels(List<String> childrenIds) {
    return childrenIds.map((id) {
      final matches = MockData.students.where((s) => s.id == id);
      if (matches.isEmpty) return id;
      final s = matches.first;
      return '${s.fullName} · ${s.classId}';
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final parentsAsync = ref.watch(parentListProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: (v) =>
                ref.read(parentListProvider.notifier).setSearchQuery(v),
            decoration: const InputDecoration(
              hintText: 'Search parents...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: parentsAsync.when(
            loading: () => const ShimmerList(itemCount: 4),
            error: (err, _) => EmptyState(
              icon: Icons.error_outline,
              title: 'Could not load parents',
              message: '$err',
            ),
            data: (parents) {
              if (parents.isEmpty) {
                return const EmptyState(
                  icon: Icons.family_restroom,
                  title: 'No parents found',
                  message: 'Try a different search, or add a parent record.',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: parents.length,
                itemBuilder: (_, i) {
                  final p = parents[i];
                  final children = _childLabels(p.childrenIds);
                  return GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.roleParent.withValues(
                          alpha: 0.12,
                        ),
                        child: const Icon(
                          Icons.family_restroom,
                          color: AppColors.roleParent,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        p.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.email ?? p.phone ?? '',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: children
                                .map(
                                  (c) => Chip(
                                    label: Text(
                                      c,
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
