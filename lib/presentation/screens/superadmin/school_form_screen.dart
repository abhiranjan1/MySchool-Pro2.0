import 'package:edu_connect/core/services/storage_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/domain/entities/school_entity.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Add-school and edit-school-and-billing screen for the Super Admin panel.
/// Pass `school: null` (route `extra`) to create a new tenant, or an
/// existing [SchoolEntity] to edit it, toggle it active/inactive, and manage
/// its billing history.
class SchoolFormScreen extends ConsumerStatefulWidget {
  const SchoolFormScreen({super.key, this.school});

  final SchoolEntity? school;

  @override
  ConsumerState<SchoolFormScreen> createState() => _SchoolFormScreenState();
}

class _SchoolFormScreenState extends ConsumerState<SchoolFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _logoUrlController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late SubscriptionPlan _plan;
  DateTime? _expiry;
  bool _isActive = true;
  bool _saving = false;
  bool _uploadingLogo = false;

  bool get _isEditing => widget.school != null;

  @override
  void initState() {
    super.initState();
    final school = widget.school;
    _nameController = TextEditingController(text: school?.name ?? '');
    _logoUrlController = TextEditingController(text: school?.logoUrl ?? '');
    _emailController = TextEditingController(text: school?.contactEmail ?? '');
    _phoneController = TextEditingController(text: school?.contactPhone ?? '');
    _addressController = TextEditingController(text: school?.address ?? '');
    _plan = school?.subscriptionPlan ?? SubscriptionPlan.trial;
    _expiry = school?.subscriptionExpiry ?? DateTime.now().add(const Duration(days: 365));
    _isActive = school?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _logoUrlController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _expiry = picked);
  }

  Future<void> _uploadLogo() async {
    final school = widget.school;
    if (school == null) return; // Need an id first — save, then upload.
    if (!StorageService.instance.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Logo upload needs a connected Firebase project. Paste a logo URL instead for now.',
          ),
        ),
      );
      return;
    }
    setState(() => _uploadingLogo = true);
    final url = await StorageService.instance.pickAndUploadSchoolLogo(
      schoolId: school.id,
    );
    if (!mounted) return;
    setState(() => _uploadingLogo = false);
    if (url != null) {
      setState(() => _logoUrlController.text = url);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final entity = SchoolEntity(
        id: widget.school?.id ?? '',
        name: _nameController.text.trim(),
        isActive: _isActive,
        createdAt: widget.school?.createdAt ?? DateTime.now(),
        logoUrl: _logoUrlController.text.trim().isEmpty
            ? null
            : _logoUrlController.text.trim(),
        subscriptionPlan: _plan,
        subscriptionExpiry: _expiry,
        contactEmail: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        contactPhone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        billingHistory: widget.school?.billingHistory ?? const [],
      );

      if (_isEditing) {
        await ref.read(schoolsListProvider.notifier).updateSchool(entity);
      } else {
        await ref.read(schoolsListProvider.notifier).createSchool(entity);
      }
      if (!mounted) return;
      context.go('/super-admin/schools');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save school: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final school = widget.school;
    if (school == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove school?'),
        content: Text(
          'This permanently removes "${school.name}" from the platform. '
          'Its students, staff, and records are not deleted, but will no '
          'longer have an owning school. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(schoolsListProvider.notifier).deleteSchool(school.id);
    if (!mounted) return;
    context.go('/super-admin/schools');
  }

  Future<void> _addPayment() async {
    final school = widget.school;
    if (school == null) return;
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    var plan = school.subscriptionPlan;

    final record = await showDialog<SchoolPaymentRecord>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Record a payment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (INR)',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<SubscriptionPlan>(
                initialValue: plan,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Plan paid for'),
                items: SubscriptionPlan.values
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => plan = value ?? plan),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text.trim());
                if (amount == null || amount <= 0) return;
                Navigator.pop(
                  context,
                  SchoolPaymentRecord(
                    id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
                    amount: amount,
                    currency: 'INR',
                    paidAt: DateTime.now(),
                    plan: plan,
                    note: noteController.text.trim().isEmpty
                        ? null
                        : noteController.text.trim(),
                    recordedBy: 'Super Admin',
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (record == null) return;
    await ref.read(schoolsListProvider.notifier).addPayment(school.id, record);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit School' : 'Add School'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove school',
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.15,
                        ),
                        backgroundImage: _logoUrlController.text.isNotEmpty
                            ? NetworkImage(_logoUrlController.text)
                            : null,
                        child: _logoUrlController.text.isEmpty
                            ? const Icon(Icons.apartment, color: AppColors.primary)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'School name',
                          ),
                          validator: (value) => (value == null || value.trim().isEmpty)
                              ? 'School name is required'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _logoUrlController,
                          decoration: const InputDecoration(
                            labelText: 'Logo URL (optional)',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_isEditing)
                        OutlinedButton.icon(
                          onPressed: _uploadingLogo ? null : _uploadLogo,
                          icon: _uploadingLogo
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.upload),
                          label: const Text('Upload'),
                        ),
                    ],
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Active'),
                      subtitle: Text(
                        _isActive
                            ? 'This school and its users can sign in normally.'
                            : 'Suspended — every user of this school is blocked at login.',
                      ),
                      value: _isActive,
                      onChanged: (value) => setState(() => _isActive = value),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Subscription',
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<SubscriptionPlan>(
                    initialValue: _plan,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Plan'),
                    items: SubscriptionPlan.values
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.displayName),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _plan = value ?? _plan),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Expiry date'),
                    subtitle: Text(
                      _expiry != null ? dateFormat.format(_expiry!) : 'Not set',
                    ),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: _pickExpiry,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contact details',
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Contact email'),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Contact phone'),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Billing history',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        TextButton.icon(
                          onPressed: _addPayment,
                          icon: const Icon(Icons.add),
                          label: const Text('Add payment'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (widget.school!.billingHistory.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('No payments recorded yet.'),
                      )
                    else
                      ...widget.school!.billingHistory.reversed.map(
                        (record) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.receipt_long_outlined),
                          title: Text(
                            '₹${record.amount.toStringAsFixed(0)} · ${record.plan.displayName}',
                          ),
                          subtitle: Text(
                            '${dateFormat.format(record.paidAt)}'
                            '${record.note != null ? ' · ${record.note}' : ''}',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Save changes' : 'Create school'),
            ),
          ],
        ),
      ),
    );
  }
}
