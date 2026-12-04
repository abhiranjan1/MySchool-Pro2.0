import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person, size: 48, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                'Rohan Mehta',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Text('Class 10-A · Roll 1042'),
              const SizedBox(height: 16),
              const Divider(),
              _infoRow(Icons.email, 'rohan.mehta@school.edu'),
              _infoRow(Icons.phone, '+91 98765 43210'),
              _infoRow(Icons.home, '42 Green Park, Mumbai'),
              _infoRow(Icons.bloodtype, 'O+'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Guardian', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              const ListTile(
                leading: Icon(Icons.family_restroom),
                title: Text('Mrs. Mehta'),
                subtitle: Text('Mother · +91 98765 11111'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class StudentLibraryBooksScreen extends StatelessWidget {
  const StudentLibraryBooksScreen({super.key});

  static const _books = [
    ('Physics Vol. 2', 'Due: 12 Aug', 'Issued'),
    ('The Alchemist', 'Due: 20 Aug', 'Issued'),
    ('History of India', 'Returned 1 Aug', 'Returned'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'Books Issued',
          value: '2',
          icon: Icons.menu_book,
          trend: '1 due soon',
        ),
        const SizedBox(height: 16),
        ..._books.map((b) {
          final isIssued = b.$3 == 'Issued';
          return GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(
                Icons.book,
                color: isIssued ? AppColors.warning : AppColors.success,
              ),
              title: Text(b.$1),
              subtitle: Text(b.$2),
              trailing: Chip(
                label: Text(
                  b.$3,
                  style: TextStyle(
                    fontSize: 11,
                    color: isIssued ? AppColors.warning : AppColors.success,
                  ),
                ),
                backgroundColor:
                    (isIssued ? AppColors.warning : AppColors.success)
                        .withValues(alpha: 0.12),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class StudentCertificatesScreen extends StatelessWidget {
  const StudentCertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _certTile(context, 'Bonafide Certificate', 'Issued 15 Jan 2026'),
        _certTile(context, 'Character Certificate', 'Issued 28 Mar 2026'),
        _certTile(context, 'Sports Achievement', 'District Level 2025'),
        _certTile(context, 'Transfer Certificate', 'Request pending'),
      ],
    );
  }

  Widget _certTile(BuildContext context, String title, String sub) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.verified, color: AppColors.primary),
        title: Text(title),
        subtitle: Text(sub),
        trailing: IconButton(
          icon: const Icon(Icons.download),
          onPressed: () {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Downloading $title...')));
          },
        ),
      ),
    );
  }
}

class StudentLeaveRequestScreen extends StatefulWidget {
  const StudentLeaveRequestScreen({super.key});

  @override
  State<StudentLeaveRequestScreen> createState() =>
      _StudentLeaveRequestScreenState();
}

class _StudentLeaveRequestScreenState extends State<StudentLeaveRequestScreen> {
  final _reason = TextEditingController();
  DateTime? _date;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apply for Leave',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (d != null) setState(() => _date = d);
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _date == null
                      ? 'Select Date'
                      : '${_date!.day}/${_date!.month}/${_date!.year}',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Reason',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Leave request sent to class teacher'),
                    ),
                  );
                },
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class StudentChatTeacherScreen extends StatefulWidget {
  const StudentChatTeacherScreen({super.key});

  @override
  State<StudentChatTeacherScreen> createState() =>
      _StudentChatTeacherScreenState();
}

class _StudentChatTeacherScreenState extends State<StudentChatTeacherScreen> {
  final _controller = TextEditingController();
  final _messages = [
    ('You', 'Ma\'am, I have a doubt in Q.5 of the worksheet.', true),
    ('Mrs. Gupta', 'Sure Rohan, bring it up in tomorrow\'s class.', false),
    ('You', 'Thank you ma\'am!', true),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text('Mrs. Gupta'),
            subtitle: Text('Mathematics · Class 10-A'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _messages.length,
            itemBuilder: (context, i) {
              final m = _messages[i];
              return Align(
                alignment: m.$3 ? Alignment.centerRight : Alignment.centerLeft,
                child: GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  child: Text(m.$2),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Message...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              IconButton.filled(
                onPressed: () => _controller.clear(),
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class StudentCalendarScreen extends StatelessWidget {
  const StudentCalendarScreen({super.key});

  static const _events = [
    ('4 Aug', 'Unit Test — Mathematics', AppColors.error),
    ('8 Aug', 'Sports Day', AppColors.success),
    ('15 Aug', 'Independence Day — Holiday', AppColors.info),
    ('22 Aug', 'Parent-Teacher Meeting', AppColors.accent),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            children: [
              Text(
                'August 2026',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              const Icon(
                Icons.calendar_month,
                size: 64,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Upcoming Events', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ..._events.map(
          (e) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: e.$3.withValues(alpha: 0.15),
                child: Text(e.$1.split(' ').first),
              ),
              title: Text(e.$2),
              subtitle: Text(e.$1),
            ),
          ),
        ),
      ],
    );
  }
}

class StudentDownloadReportCardScreen extends StatelessWidget {
  const StudentDownloadReportCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'Term 1 Average',
          value: '89%',
          icon: Icons.grade,
          trend: 'Rank 12/42',
        ),
        const SizedBox(height: 16),
        _reportCard(context, 'Term 1 Report Card', '2025–26', 'Published'),
        _reportCard(context, 'Term 2 Report Card', '2025–26', 'Pending'),
        _reportCard(context, 'Annual Report', '2024–25', 'Available'),
      ],
    );
  }

  Widget _reportCard(
    BuildContext context,
    String title,
    String year,
    String status,
  ) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.description, color: AppColors.primary),
        title: Text(title),
        subtitle: Text('$year · $status'),
        trailing: status != 'Pending'
            ? FilledButton.tonal(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Downloading $title...')),
                  );
                },
                child: const Text('PDF'),
              )
            : const Chip(label: Text('Soon')),
      ),
    );
  }
}
