import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class _Student {
  const _Student({
    required this.name,
    required this.className,
    required this.rollNo,
    required this.status,
  });

  final String name;
  final String className;
  final String rollNo;
  final String status;
}

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static const _students = [
    _Student(name: 'Rohan Mehta', className: '10-A', rollNo: '1042', status: 'Active'),
    _Student(name: 'Ananya Patel', className: '8-B', rollNo: '0821', status: 'Active'),
    _Student(name: 'Kabir Singh', className: '12-C', rollNo: '1205', status: 'Active'),
    _Student(name: 'Isha Verma', className: '6-A', rollNo: '0618', status: 'Inactive'),
    _Student(name: 'Dev Sharma', className: '9-B', rollNo: '0933', status: 'Active'),
    _Student(name: 'Sara Khan', className: '11-A', rollNo: '1107', status: 'Active'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_Student> get _filtered {
    if (_query.isEmpty) return _students;
    final q = _query.toLowerCase();
    return _students
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.className.toLowerCase().contains(q) ||
              s.rollNo.contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.person_add),
        label: const Text('Add Student'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search students...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
              itemCount: _filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final s = _filtered[index];
                final active = s.status == 'Active';
                return GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                      child: Text(
                        s.name.substring(0, 1),
                        style: const TextStyle(color: AppColors.primary),
                      ),
                    ),
                    title: Text(s.name),
                    subtitle: Text('${s.className} · Roll ${s.rollNo}'),
                    trailing: Chip(
                      label: Text(s.status, style: const TextStyle(fontSize: 11)),
                      backgroundColor: active
                          ? AppColors.success.withValues(alpha: 0.15)
                          : AppColors.error.withValues(alpha: 0.12),
                      labelStyle: TextStyle(
                        color: active ? AppColors.success : AppColors.error,
                      ),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    onTap: () {},
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
