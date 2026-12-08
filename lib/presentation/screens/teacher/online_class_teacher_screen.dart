import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/class_section_ids.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/online_class_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/online_class_provider.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// Lets a teacher schedule a live session (hosted on an external provider —
/// this app has no built-in video calling) and start/join it when it's time.
/// Previously this always scheduled against a single hardcoded "Class 10 /
/// Section A" — now the teacher picks which of the school's own
/// classes/sections the session is for.
class OnlineClassTeacherScreen extends ConsumerWidget {
  const OnlineClassTeacherScreen({super.key});

  Color _statusColor(OnlineClassStatus status) {
    switch (status) {
      case OnlineClassStatus.scheduled:
        return AppColors.info;
      case OnlineClassStatus.live:
        return AppColors.success;
      case OnlineClassStatus.ended:
        return AppColors.lightOnSurfaceVariant;
      case OnlineClassStatus.cancelled:
        return AppColors.error;
    }
  }

  Future<void> _openScheduleDialog(
    BuildContext context,
    WidgetRef ref,
    List<String> classes,
    List<String> sections,
  ) async {
    final titleController = TextEditingController();
    final urlController = TextEditingController();
    final subjects = const [
      'subject_math',
      'subject_science',
      'subject_english',
      'subject_hindi',
    ];
    String subject = subjects.first;
    DateTime scheduledAt = DateTime.now().add(const Duration(hours: 1));
    int durationMinutes = 30;
    String selectedClass = classes.firstWhere(
      (c) => classIdFor(c) == ref.read(onlineClassClassIdProvider),
      orElse: () => classes.first,
    );
    String selectedSection = sections.firstWhere(
      (s) => sectionIdFor(s) == ref.read(onlineClassSectionIdProvider),
      orElse: () => sections.first,
    );

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('Schedule Online Class'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedClass,
                            decoration: const InputDecoration(labelText: 'Class'),
                            items: classes
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => selectedClass = v ?? selectedClass),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedSection,
                            decoration: const InputDecoration(labelText: 'Section'),
                            items: sections
                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => selectedSection = v ?? selectedSection),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: urlController,
                      decoration: const InputDecoration(
                        labelText: 'Meeting link',
                        hintText: 'Zoom / Google Meet / Teams link',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: subject,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      items: subjects
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.replaceFirst('subject_', '').capitalize()),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => subject = v ?? subject),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: durationMinutes,
                      decoration: const InputDecoration(
                        labelText: 'Duration (minutes)',
                      ),
                      items: const [15, 30, 45, 60, 90]
                          .map(
                            (d) => DropdownMenuItem(value: d, child: Text('$d min')),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => durationMinutes = v ?? durationMinutes),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'When: ${DateFormat('MMM d, h:mm a').format(scheduledAt)}',
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: dialogContext,
                              initialDate: scheduledAt,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 90)),
                            );
                            if (date == null || !dialogContext.mounted) return;
                            final time = await showTimePicker(
                              context: dialogContext,
                              initialTime: TimeOfDay.fromDateTime(scheduledAt),
                            );
                            if (time == null) return;
                            setState(() {
                              scheduledAt = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          },
                          icon: const Icon(Icons.schedule, size: 16),
                          label: const Text('Pick time'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Schedule'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created != true || !context.mounted) return;
    final title = titleController.text.trim();
    final url = urlController.text.trim();
    if (title.isEmpty || url.isEmpty) {
      context.showErrorSnackBar('Title and meeting link are required');
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    final classId = classIdFor(selectedClass);
    final sectionId = sectionIdFor(selectedSection);
    await ref.read(onlineClassListProvider.notifier).addClass(
      OnlineClassEntity(
        id: 'class_${DateTime.now().microsecondsSinceEpoch}',
        schoolId: ref.read(currentSchoolIdProvider),
        classId: classId,
        sectionId: sectionId,
        subjectId: subject,
        title: title,
        meetingUrl: url,
        scheduledAt: scheduledAt,
        durationMinutes: durationMinutes,
        hostedBy: currentUser?.id ?? 'teacher',
        status: OnlineClassStatus.scheduled,
      ),
    );
    // Switch the list to whichever class/section was just scheduled for, so
    // the new session is immediately visible.
    await ref
        .read(onlineClassListProvider.notifier)
        .setClassAndSection(classId, sectionId);
    if (context.mounted) {
      context.showSuccessSnackBar('"$title" scheduled');
    }
  }

  Future<void> _joinMeeting(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    final launched = uri == null ? false : await launchUrl(uri);
    if (!launched && context.mounted) {
      context.showErrorSnackBar('Could not open the meeting link');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolAsync = ref.watch(currentSchoolProvider);

    return schoolAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load school settings',
        message: '$err',
      ),
      data: (school) {
        final classes = school?.classes ?? const [];
        final sections = school?.sections ?? const [];
        if (classes.isEmpty || sections.isEmpty) {
          return const EmptyState(
            icon: Icons.class_outlined,
            title: 'No classes/sections set up yet',
            message: 'Ask your admin to set these up under "Classes & Sections".',
          );
        }
        return _buildBody(context, ref, classes, sections);
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    List<String> classes,
    List<String> sections,
  ) {
    final classesAsync = ref.watch(onlineClassListProvider);
    final selectedClassId = ref.watch(onlineClassClassIdProvider);
    final selectedSectionId = ref.watch(onlineClassSectionIdProvider);
    final selectedClass = classes.firstWhere(
      (c) => classIdFor(c) == selectedClassId,
      orElse: () => classes.first,
    );
    final selectedSection = sections.firstWhere(
      (s) => sectionIdFor(s) == selectedSectionId,
      orElse: () => sections.first,
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openScheduleDialog(context, ref, classes, sections),
        icon: const Icon(Icons.video_call),
        label: const Text('Schedule'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedClass,
                    decoration: const InputDecoration(labelText: 'Class'),
                    items: classes
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (c) {
                      if (c == null) return;
                      ref
                          .read(onlineClassListProvider.notifier)
                          .setClassAndSection(classIdFor(c), sectionIdFor(selectedSection));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedSection,
                    decoration: const InputDecoration(labelText: 'Section'),
                    items: sections
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (s) {
                      if (s == null) return;
                      ref
                          .read(onlineClassListProvider.notifier)
                          .setClassAndSection(classIdFor(selectedClass), sectionIdFor(s));
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildList(context, ref, classesAsync)),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<OnlineClassEntity>> classesAsync,
  ) {
    return classesAsync.when(
        loading: () =>
            const ShimmerList(padding: EdgeInsets.fromLTRB(16, 16, 16, 88)),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load online classes',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(onlineClassListProvider.notifier).refresh(),
        ),
        data: (classes) {
          if (classes.isEmpty) {
            return const EmptyState(
              icon: Icons.videocam_outlined,
              title: 'No online classes scheduled',
              message: 'Tap "Schedule" to set up a live session.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.read(onlineClassListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: classes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = classes[index];
                final color = _statusColor(item.status);
                final canJoin = item.status == OnlineClassStatus.scheduled ||
                    item.status == OnlineClassStatus.live;
                return GlassCard(
                  child: ListTile(
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${item.subjectId.replaceFirst('subject_', '').capitalize()} · '
                      '${DateFormat('MMM d, h:mm a').format(item.scheduledAt)} · '
                      '${item.durationMinutes} min',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          label: Text(
                            item.status.name,
                            style: TextStyle(color: color, fontSize: 12),
                          ),
                          backgroundColor: color.withValues(alpha: 0.12),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                        if (canJoin)
                          IconButton(
                            icon: const Icon(Icons.launch),
                            tooltip: 'Join',
                            onPressed: () =>
                                _joinMeeting(context, item.meetingUrl),
                          ),
                        PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'cancel') {
                              await ref
                                  .read(onlineClassListProvider.notifier)
                                  .setStatus(item.id, OnlineClassStatus.cancelled);
                            } else if (value == 'delete') {
                              await ref
                                  .read(onlineClassListProvider.notifier)
                                  .deleteClass(item.id);
                            }
                          },
                          itemBuilder: (context) => [
                            if (item.status == OnlineClassStatus.scheduled)
                              const PopupMenuItem(
                                value: 'cancel',
                                child: Text('Cancel'),
                              ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Remove'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      );
  }
}
