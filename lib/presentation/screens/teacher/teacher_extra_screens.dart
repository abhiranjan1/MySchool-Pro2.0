import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/exam_entity.dart';
import 'package:edu_connect/domain/entities/exam_result_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/domain/entities/timetable_entry_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/exam_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:edu_connect/presentation/providers/teacher_provider.dart';
import 'package:edu_connect/presentation/providers/timetable_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ---------------------------------------------------------------------------
// Marks Entry
// ---------------------------------------------------------------------------

class TeacherMarksScreen extends ConsumerStatefulWidget {
  const TeacherMarksScreen({super.key});

  @override
  ConsumerState<TeacherMarksScreen> createState() => _TeacherMarksScreenState();
}

class _TeacherMarksScreenState extends ConsumerState<TeacherMarksScreen> {
  String? _selectedExamId;
  final Map<String, TextEditingController> _scores = {};
  bool _saving = false;

  TextEditingController _controllerFor(String studentId) {
    return _scores.putIfAbsent(studentId, () => TextEditingController());
  }

  @override
  void dispose() {
    for (final c in _scores.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _saveMarks(ExamEntity exam, List<StudentEntity> students) async {
    setState(() => _saving = true);
    final repo = ref.read(examResultRepositoryProvider);
    var savedCount = 0;
    for (final student in students) {
      final text = _scores[student.id]?.text.trim();
      if (text == null || text.isEmpty) continue;
      final marks = double.tryParse(text);
      if (marks == null) continue;
      await repo.upsertResult(
        ExamResultEntity(
          id: 'result_${exam.id}_${student.id}',
          examId: exam.id,
          studentId: student.id,
          schoolId: ref.read(currentSchoolIdProvider),
          subject: exam.subjectId ?? exam.name,
          marksObtained: marks,
          totalMarks: exam.totalMarks,
        ),
      );
      savedCount++;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    context.showSuccessSnackBar(
      savedCount == 0
          ? 'Enter at least one mark before saving'
          : 'Marks saved for $savedCount students · ${exam.name}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final examsAsync = ref.watch(examListProvider);
    final studentsAsync = ref.watch(studentListProvider);

    return examsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load exams',
        message: '$error',
        isError: true,
      ),
      data: (exams) {
        if (exams.isEmpty) {
          return const EmptyState(
            icon: Icons.quiz_outlined,
            title: 'No exams scheduled yet',
            message: 'Marks entry opens once an exam is created.',
          );
        }
        _selectedExamId ??= exams.first.id;
        final exam = exams.firstWhere(
          (e) => e.id == _selectedExamId,
          orElse: () => exams.first,
        );

        return studentsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => EmptyState(
            icon: Icons.error_outline,
            title: 'Could not load students',
            message: '$error',
            isError: true,
          ),
          data: (students) {
            if (students.isEmpty) {
              return const EmptyState(
                icon: Icons.groups_outlined,
                title: 'No students in this class',
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<String>(
                    initialValue: exam.id,
                    decoration: const InputDecoration(labelText: 'Assessment'),
                    items: exams
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.id,
                            child: Text('${e.name} · ${e.subjectId ?? ''}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedExamId = v),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: students.map((student) {
                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                student.fullName,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: TextField(
                                controller: _controllerFor(student.id),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  suffixText: '/${exam.totalMarks.round()}',
                                  isDense: true,
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton.icon(
                    onPressed: _saving ? null : () => _saveMarks(exam, students),
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: const Text('Save Marks'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Schedule
// ---------------------------------------------------------------------------

const _weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

class TeacherScheduleScreen extends ConsumerWidget {
  const TeacherScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timetableAsync = ref.watch(timetableEntriesProvider);
    final currentUser = ref.watch(currentUserProvider);
    final teachersAsync = ref.watch(teacherListProvider);
    final myTeacherId = teachersAsync.maybeWhen(
      data: (teachers) {
        for (final t in teachers) {
          if (t.userId == currentUser?.id) return t.id;
        }
        return null;
      },
      orElse: () => null,
    );

    return timetableAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load schedule',
        message: '$error',
        isError: true,
      ),
      data: (allEntries) {
        final filtered = myTeacherId == null
            ? const <TimetableEntryEntity>[]
            : allEntries.where((e) => e.teacherId == myTeacherId).toList();
        final effective = filtered.isEmpty ? allEntries : filtered;

        final todayIndex = DateTime.now().weekday - 1;
        final today = effective.where((e) => e.day == todayIndex).toList()
          ..sort((a, b) => a.period.compareTo(b.period));
        final sortedAll = List.of(effective)
          ..sort((a, b) {
            final dayCompare = a.day.compareTo(b.day);
            return dayCompare != 0 ? dayCompare : a.period.compareTo(b.period);
          });

        if (effective.isEmpty) {
          return const EmptyState(
            icon: Icons.calendar_today_outlined,
            title: 'No timetable entries yet',
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StatCard(
              label: 'Classes Today',
              value: '${today.length}',
              icon: Icons.class_,
              trend: today.isEmpty
                  ? 'No periods today'
                  : 'Next: Period ${today.first.period} · ${today.first.subject}',
            ),
            const SizedBox(height: 16),
            Text('Today', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (today.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No periods scheduled today.'),
              )
            else
              ...today.map(
                (e) => _ScheduleTile(
                  day: _weekdayNames[e.day],
                  period: e.period,
                  subject: e.subject,
                ),
              ),
            const SizedBox(height: 16),
            Text('This Week', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...sortedAll.map(
              (e) => _ScheduleTile(
                day: _weekdayNames[e.day],
                period: e.period,
                subject: e.subject,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({
    required this.day,
    required this.period,
    required this.subject,
  });

  final String day;
  final int period;
  final String subject;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Text(
            'P$period',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(subject),
        subtitle: Text('$day · Period $period'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Chat
// ---------------------------------------------------------------------------

class TeacherChatScreen extends StatefulWidget {
  const TeacherChatScreen({super.key});

  @override
  State<TeacherChatScreen> createState() => _TeacherChatScreenState();
}

class _TeacherChatScreenState extends State<TeacherChatScreen> {
  final _controller = TextEditingController();
  final _messages = <_ChatMessage>[
    _ChatMessage('Mrs. Sharma (Parent)', 'Is Rohan present today?', false, '9:12 AM'),
    _ChatMessage('You', 'Yes, Rohan is present. He participated well in class.', true, '9:15 AM'),
    _ChatMessage('Ananya Patel', 'Ma\'am, can you share the homework for today?', false, '10:02 AM'),
    _ChatMessage('You', 'Uploaded on the portal — Algebra Ch.5 worksheet.', true, '10:05 AM'),
    _ChatMessage('Principal Office', 'Staff meeting at 3 PM in conference room.', false, '11:30 AM'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage('You', text, true, 'Now'));
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownMenu<String>(
            initialSelection: '10-A Parents Group',
            label: const Text('Conversation'),
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: '10-A Parents Group', label: '10-A Parents Group'),
              DropdownMenuEntry(value: 'Ananya Patel', label: 'Ananya Patel'),
              DropdownMenuEntry(value: 'Staff Channel', label: 'Staff Channel'),
            ],
            onSelected: (_) {},
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _messages.length,
            itemBuilder: (context, i) {
              final m = _messages[i];
              return Align(
                alignment: m.isMine ? Alignment.centerRight : Alignment.centerLeft,
                child: GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
                    child: Column(
                      crossAxisAlignment:
                          m.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        if (!m.isMine)
                          Text(m.sender,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(m.text),
                        const SizedBox(height: 4),
                        Text(m.time, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatMessage {
  const _ChatMessage(this.sender, this.text, this.isMine, this.time);
  final String sender;
  final String text;
  final bool isMine;
  final String time;
}
