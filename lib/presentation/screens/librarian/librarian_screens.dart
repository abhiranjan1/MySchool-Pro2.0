import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LibrarianDashboard extends StatelessWidget {
  const LibrarianDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const StatCard(
            label: 'Books Issued',
            value: '342',
            icon: Icons.menu_book,
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Overdue',
                  value: '18',
                  icon: Icons.warning,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Available',
                  value: '4,820',
                  icon: Icons.library_books,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Issue Book'),
                onPressed: () => context.go('/librarian/issue'),
              ),
              ActionChip(
                label: const Text('Return Book'),
                onPressed: () => context.go('/librarian/return'),
              ),
              ActionChip(
                label: const Text('Search'),
                onPressed: () => context.go('/librarian/search'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: ListTile(
              leading: Icon(
                Icons.local_library,
                color: AppColors.roleLibrarian,
              ),
              title: const Text('Issue / Return'),
              subtitle: const Text('Scan barcode to process'),
              trailing: const Icon(Icons.qr_code_scanner),
              onTap: () => context.go('/librarian/issue'),
            ),
          ),
        ],
      ),
    );
  }
}

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  static const _books = [
    ('Physics Vol. 2', 'NCERT', '42 available', '530-PHY-02'),
    ('The Alchemist', 'Paulo Coelho', '8 available', 'FIC-ALC-01'),
    ('History of India', 'Bipan Chandra', '15 available', '930-HIS-04'),
    ('Organic Chemistry', 'Morrison', '3 available', '547-ORG-12'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _books.length,
      itemBuilder: (context, i) {
        final b = _books[i];
        return GlassCard(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.book, color: AppColors.roleLibrarian),
            title: Text(b.$1),
            subtitle: Text('${b.$2} · ${b.$3}'),
            trailing: Text(b.$4, style: const TextStyle(fontSize: 11)),
          ),
        );
      },
    );
  }
}

class IssueBookScreen extends StatefulWidget {
  const IssueBookScreen({super.key});

  @override
  State<IssueBookScreen> createState() => _IssueBookScreenState();
}

class _IssueBookScreenState extends State<IssueBookScreen> {
  final _student = TextEditingController();
  final _bookId = TextEditingController();

  @override
  void dispose() {
    _student.dispose();
    _bookId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            children: [
              TextField(
                controller: _student,
                decoration: const InputDecoration(
                  labelText: 'Student ID / Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _bookId,
                decoration: const InputDecoration(
                  labelText: 'Book Barcode',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.qr_code_scanner),
                ),
              ),
              const SizedBox(height: 12),
              const ListTile(
                leading: Icon(Icons.calendar_today),
                title: Text('Due Date'),
                subtitle: Text('12 August 2026 (14 days)'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Book issued successfully')),
                  );
                },
                icon: const Icon(Icons.check),
                label: const Text('Issue Book'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ReturnBookScreen extends StatefulWidget {
  const ReturnBookScreen({super.key});

  @override
  State<ReturnBookScreen> createState() => _ReturnBookScreenState();
}

class _ReturnBookScreenState extends State<ReturnBookScreen> {
  final _bookId = TextEditingController();

  @override
  void dispose() {
    _bookId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            children: [
              TextField(
                controller: _bookId,
                decoration: const InputDecoration(
                  labelText: 'Book Barcode',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.qr_code_scanner),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Book returned. No fine due.'),
                    ),
                  );
                },
                icon: const Icon(Icons.input),
                label: const Text('Process Return'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Pending Returns', style: Theme.of(context).textTheme.titleMedium),
        GlassCard(
          margin: const EdgeInsets.only(top: 8),
          child: const ListTile(
            title: Text('Physics Vol. 2'),
            subtitle: Text('Rohan Mehta · Due today'),
            trailing: Icon(Icons.warning_amber, color: AppColors.warning),
          ),
        ),
      ],
    );
  }
}

class FinesScreen extends StatelessWidget {
  const FinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'Outstanding Fines',
          value: '₹2,840',
          icon: Icons.gavel,
          trend: '18 students',
        ),
        const SizedBox(height: 16),
        ...[
          ('Kabir Singh', '₹120', '3 days overdue'),
          ('Priya Nair', '₹80', '2 days overdue'),
          ('Arjun Das', '₹200', '5 days overdue'),
        ].map(
          (f) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(f.$1),
              subtitle: Text(f.$3),
              trailing: FilledButton.tonal(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Fine ${f.$2} collected from ${f.$1}'),
                    ),
                  );
                },
                child: Text(f.$2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SearchBooksScreen extends StatefulWidget {
  const SearchBooksScreen({super.key});

  @override
  State<SearchBooksScreen> createState() => _SearchBooksScreenState();
}

class _SearchBooksScreenState extends State<SearchBooksScreen> {
  String _query = '';

  static const _all = [
    'Physics Vol. 2',
    'The Alchemist',
    'History of India',
    'Organic Chemistry',
    'Mathematics Part 1',
  ];

  @override
  Widget build(BuildContext context) {
    final results = _query.isEmpty
        ? _all
        : _all
              .where((b) => b.toLowerCase().contains(_query.toLowerCase()))
              .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            hintText: 'Search by title, author, ISBN...',
            leading: const Icon(Icons.search),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: results.length,
            itemBuilder: (context, i) => GlassCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.menu_book),
                title: Text(results[i]),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
