import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AccountantDashboard extends StatelessWidget {
  const AccountantDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StatCard(
            label: 'Collected Today',
            value: '₹1,24,500',
            icon: Icons.payments,
            trend: '+12% vs yesterday',
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Pending',
                  value: '₹8.4L',
                  icon: Icons.pending,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Receipts',
                  value: '48',
                  icon: Icons.receipt,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(context, 'Collect Fee', '/accountant/collection'),
              _chip(context, 'Add Expense', '/accountant/expenses'),
              _chip(context, 'Generate Invoice', '/accountant/invoices'),
              _chip(context, 'Run Payroll', '/accountant/payroll'),
              _chip(context, 'GST Report', '/accountant/gst'),
              _chip(context, 'Export Data', '/accountant/export'),
            ],
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: ListTile(
              leading: Icon(
                Icons.account_balance_wallet,
                color: AppColors.roleAccountant,
              ),
              title: const Text('Fee reconciliation'),
              subtitle: const Text('124 transactions pending review'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/accountant/collection'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, String path) {
    return ActionChip(label: Text(label), onPressed: () => context.go(path));
  }
}

class FeeCollectionScreen extends StatefulWidget {
  const FeeCollectionScreen({super.key});

  @override
  State<FeeCollectionScreen> createState() => _FeeCollectionScreenState();
}

class _FeeCollectionScreenState extends State<FeeCollectionScreen> {
  final _student = TextEditingController(text: 'Rohan Mehta');
  final _amount = TextEditingController(text: '12500');

  @override
  void dispose() {
    _student.dispose();
    _amount.dispose();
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
                  labelText: 'Student',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownMenu<String>(
                initialSelection: 'Cash',
                label: const Text('Mode'),
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'Cash', label: 'Cash'),
                  DropdownMenuEntry(value: 'UPI', label: 'UPI'),
                  DropdownMenuEntry(value: 'Cheque', label: 'Cheque'),
                ],
                onSelected: (_) {},
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Receipt #RCP-4821 generated'),
                    ),
                  );
                },
                icon: const Icon(Icons.receipt),
                label: const Text('Record Payment'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Recent Collections',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        ...[
          'Ananya Patel · ₹12,500',
          'Kabir Singh · ₹12,500',
          'Isha Verma · ₹8,000',
        ].map(
          (t) => GlassCard(
            margin: const EdgeInsets.only(top: 8),
            child: ListTile(
              title: Text(t),
              trailing: const Icon(
                Icons.check_circle,
                color: AppColors.success,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'This Month',
          value: '₹2.8L',
          icon: Icons.money_off,
          trend: '18 entries',
        ),
        const SizedBox(height: 16),
        ...[
          ('Electricity Bill', '₹45,000', 'Utilities'),
          ('Lab Supplies', '₹28,500', 'Academic'),
          ('Bus Maintenance', '₹62,000', 'Transport'),
        ].map(
          (e) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(e.$1),
              subtitle: Text(e.$3),
              trailing: Text(
                e.$2,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        FilledButton.tonalIcon(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Add Expense'),
        ),
      ],
    );
  }
}

class IncomeScreen extends StatelessWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Fee Income',
                value: '₹42L',
                icon: Icons.school,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Other',
                value: '₹3.2L',
                icon: Icons.attach_money,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            children: [
              _incomeRow('Tuition Fees', '₹32,00,000', 0.76),
              _incomeRow('Transport Fees', '₹6,50,000', 0.15),
              _incomeRow('Lab & Misc', '₹3,50,000', 0.09),
            ],
          ),
        ),
      ],
    );
  }

  Widget _incomeRow(String label, String amount, double share) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(amount, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          LinearProgressIndicator(
            value: share,
            color: AppColors.roleAccountant,
          ),
        ],
      ),
    );
  }
}

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.tonalIcon(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Create Invoice'),
        ),
        const SizedBox(height: 16),
        ...[
          ('INV-2026-0842', 'Green Valley Pvt Ltd', '₹1,25,000', 'Paid'),
          ('INV-2026-0841', 'Tech Supplies Co.', '₹48,500', 'Pending'),
          ('INV-2026-0840', 'Stationery Mart', '₹12,800', 'Paid'),
        ].map(
          (i) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(i.$1),
              subtitle: Text('${i.$2} · ${i.$4}'),
              trailing: Text(
                i.$3,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SalaryPayrollScreen extends StatelessWidget {
  const SalaryPayrollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'Payroll Due',
          value: '₹18.6L',
          icon: Icons.people,
          trend: '64 staff · Aug 2026',
        ),
        const SizedBox(height: 16),
        ...[
          ('Teaching Staff', '42', '₹12,40,000'),
          ('Non-Teaching', '18', '₹4,20,000'),
          ('Transport', '4', '₹2,00,000'),
        ].map(
          (r) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(r.$1),
              subtitle: Text('${r.$2} employees'),
              trailing: Text(
                r.$3,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        FilledButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Payroll processed for August 2026'),
              ),
            );
          },
          child: const Text('Process Payroll'),
        ),
      ],
    );
  }
}

class GstReportsScreen extends StatelessWidget {
  const GstReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'GST Collected',
                value: '₹4.2L',
                icon: Icons.account_balance,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Payable',
                value: '₹3.8L',
                icon: Icons.payment,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...[
          'GSTR-1 (Jul 2026)',
          'GSTR-3B (Jul 2026)',
          'Annual Return FY25',
        ].map(
          (r) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(r),
              trailing: FilledButton.tonal(
                onPressed: () {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Downloading $r...')));
                },
                child: const Text('Download'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final _selected = <String>{'Fees', 'Expenses'};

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
                'Export Data',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              ...['Fees', 'Expenses', 'Income', 'Payroll', 'GST'].map(
                (item) => CheckboxListTile(
                  title: Text(item),
                  value: _selected.contains(item),
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _selected.add(item);
                      } else {
                        _selected.remove(item);
                      }
                    });
                  },
                ),
              ),
              DropdownMenu<String>(
                initialSelection: 'CSV',
                label: const Text('Format'),
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'CSV', label: 'CSV'),
                  DropdownMenuEntry(value: 'Excel', label: 'Excel'),
                  DropdownMenuEntry(value: 'PDF', label: 'PDF'),
                ],
                onSelected: (_) {},
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Exporting ${_selected.join(', ')}...'),
                    ),
                  );
                },
                icon: const Icon(Icons.download),
                label: const Text('Export'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
