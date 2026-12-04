import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';

class ParentPayFeesScreen extends StatefulWidget {
  const ParentPayFeesScreen({super.key});

  @override
  State<ParentPayFeesScreen> createState() => _ParentPayFeesScreenState();
}

class _ParentPayFeesScreenState extends State<ParentPayFeesScreen> {
  String _method = 'UPI';
  bool _processing = false;

  static const _breakdown = [
    ('Tuition Fee', '₹8,000'),
    ('Transport Fee', '₹2,500'),
    ('Lab Fee', '₹2,000'),
  ];

  void _pay() async {
    setState(() => _processing = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _processing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment successful! Receipt sent to email.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'Outstanding',
          value: '₹12,500',
          icon: Icons.warning_amber,
          trend: 'Due by 15 Aug',
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fee Breakdown',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              ..._breakdown.map(
                (b) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(b.$1)),
                      Text(
                        b.$2,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    '₹12,500',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'UPI',
              label: Text('UPI'),
              icon: Icon(Icons.qr_code),
            ),
            ButtonSegment(
              value: 'Card',
              label: Text('Card'),
              icon: Icon(Icons.credit_card),
            ),
            ButtonSegment(
              value: 'NetBanking',
              label: Text('Bank'),
              icon: Icon(Icons.account_balance),
            ),
          ],
          selected: {_method},
          onSelectionChanged: (s) => setState(() => _method = s.first),
        ),
        const SizedBox(height: 16),
        if (_method == 'UPI')
          GlassCard(
            child: Column(
              children: [
                const Icon(
                  Icons.qr_code_2,
                  size: 120,
                  color: AppColors.primary,
                ),
                const Text('Scan to pay ₹12,500'),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'UPI ID',
                    hintText: 'name@upi',
                  ),
                ),
              ],
            ),
          ),
        if (_method == 'Card')
          const GlassCard(
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Card Number',
                    hintText: '4111 1111 1111 1111',
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(labelText: 'Expiry'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(labelText: 'CVV'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _processing ? null : _pay,
          icon: _processing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.lock),
          label: Text(_processing ? 'Processing...' : 'Pay ₹12,500'),
        ),
      ],
    );
  }
}

class ParentLiveBusScreen extends StatelessWidget {
  const ParentLiveBusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.directions_bus, color: AppColors.roleTransport),
                  const SizedBox(width: 8),
                  Text(
                    'Bus Route 7',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Chip(
                    label: const Text(
                      'On Route',
                      style: TextStyle(fontSize: 11),
                    ),
                    backgroundColor: AppColors.success.withValues(alpha: 0.15),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Driver: Rajesh Kumar · MH-04-AB-1234'),
              const Text('Stop: Green Park Gate · +91 98765 43210'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.1),
                  AppColors.info.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map, size: 48, color: AppColors.primary),
                  SizedBox(height: 8),
                  Text('Live Map Placeholder'),
                  Text(
                    'Bus is 1.2 km away',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const StatCard(
          label: 'ETA to Stop',
          value: '8 min',
          icon: Icons.schedule,
          trend: 'Arriving 7:42 AM',
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: 0.65,
          color: AppColors.primary,
          minHeight: 8,
        ),
        const SizedBox(height: 8),
        const Text('Last updated: 2 min ago'),
      ],
    );
  }
}

class ParentPtmScheduleScreen extends StatelessWidget {
  const ParentPtmScheduleScreen({super.key});

  static const _slots = [
    ('Mrs. Gupta', 'Mathematics', '12 Aug · 10:00 AM', 'Confirmed'),
    ('Mr. Patel', 'Science', '12 Aug · 10:30 AM', 'Pending'),
    ('Ms. Singh', 'English', '12 Aug · 11:00 AM', 'Available'),
  ];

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
                'Parent-Teacher Meeting',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Text('12 August 2026 · 9:00 AM – 1:00 PM'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._slots.map((s) {
          final color = s.$4 == 'Confirmed'
              ? AppColors.success
              : s.$4 == 'Pending'
              ? AppColors.warning
              : AppColors.info;
          return GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(s.$1),
              subtitle: Text('${s.$2} · ${s.$3}'),
              trailing: Chip(
                label: Text(s.$4, style: TextStyle(fontSize: 11, color: color)),
                backgroundColor: color.withValues(alpha: 0.12),
              ),
              onTap: s.$4 == 'Available'
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Booked slot with ${s.$1}')),
                      );
                    }
                  : null,
            ),
          );
        }),
      ],
    );
  }
}

class ParentComplaintsScreen extends StatefulWidget {
  const ParentComplaintsScreen({super.key});

  @override
  State<ParentComplaintsScreen> createState() => _ParentComplaintsScreenState();
}

class _ParentComplaintsScreenState extends State<ParentComplaintsScreen> {
  final _subject = TextEditingController();
  final _body = TextEditingController();

  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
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
                'Submit Complaint',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              DropdownMenu<String>(
                initialSelection: 'Academic',
                label: const Text('Category'),
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'Academic', label: 'Academic'),
                  DropdownMenuEntry(value: 'Transport', label: 'Transport'),
                  DropdownMenuEntry(value: 'Fees', label: 'Fees'),
                  DropdownMenuEntry(value: 'Other', label: 'Other'),
                ],
                onSelected: (_) {},
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _subject,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _body,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Details',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Complaint submitted. Ticket #PT-2841'),
                    ),
                  );
                },
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Previous', style: Theme.of(context).textTheme.titleMedium),
        GlassCard(
          margin: const EdgeInsets.only(top: 8),
          child: const ListTile(
            title: Text('Bus timing issue'),
            subtitle: Text('Resolved · 20 Jul 2026'),
            trailing: Icon(Icons.check_circle, color: AppColors.success),
          ),
        ),
      ],
    );
  }
}

class ParentPerformanceAnalyticsScreen extends StatelessWidget {
  const ParentPerformanceAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Avg. Score',
                value: '89%',
                icon: Icons.grade,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Attendance',
                value: '96%',
                icon: Icons.fact_check,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Subject Trends',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _trendBar('Mathematics', 0.92),
              _trendBar('Science', 0.88),
              _trendBar('English', 0.85),
              _trendBar('Hindi', 0.90),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Insights', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              const ListTile(
                leading: Icon(Icons.trending_up, color: AppColors.success),
                title: Text('Improved in Science'),
                subtitle: Text('+6% from last term'),
              ),
              const ListTile(
                leading: Icon(Icons.lightbulb, color: AppColors.accent),
                title: Text('Focus area: English writing'),
                subtitle: Text('Teacher recommendation'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _trendBar(String subject, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 88, child: Text(subject)),
          Expanded(
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 8),
          Text('${(value * 100).round()}%'),
        ],
      ),
    );
  }
}

class ParentNotificationsScreen extends StatelessWidget {
  const ParentNotificationsScreen({super.key});

  static const _notifications = [
    ('Fee reminder', 'Term 2 fee due by 15 Aug', '2h ago', Icons.payments),
    (
      'Attendance alert',
      'Rohan was absent on 1 Aug',
      '1d ago',
      Icons.fact_check,
    ),
    ('PTM scheduled', 'Meeting on 12 Aug at 10 AM', '2d ago', Icons.event),
    ('Homework', 'Algebra worksheet due tomorrow', '3d ago', Icons.assignment),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _notifications.length,
      itemBuilder: (context, i) {
        final n = _notifications[i];
        return GlassCard(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              child: Icon(n.$4, color: AppColors.primary, size: 20),
            ),
            title: Text(n.$1),
            subtitle: Text(n.$2),
            trailing: Text(n.$3, style: const TextStyle(fontSize: 11)),
          ),
        );
      },
    );
  }
}
