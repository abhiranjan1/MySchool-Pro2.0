import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Marks Entry
// ---------------------------------------------------------------------------

class TeacherMarksScreen extends StatefulWidget {
  const TeacherMarksScreen({super.key});

  @override
  State<TeacherMarksScreen> createState() => _TeacherMarksScreenState();
}

class _TeacherMarksScreenState extends State<TeacherMarksScreen> {
  String _exam = 'Unit Test 2';
  String _subject = 'Mathematics';
  final Map<String, TextEditingController> _scores = {
    'Rohan Mehta': TextEditingController(text: '92'),
    'Ananya Patel': TextEditingController(text: '88'),
    'Kabir Singh': TextEditingController(text: '76'),
    'Isha Verma': TextEditingController(text: '95'),
    'Dev Sharma': TextEditingController(text: '84'),
  };

  @override
  void dispose() {
    for (final c in _scores.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _saveMarks() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Marks saved for $_exam · $_subject'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: DropdownMenu<String>(
                  initialSelection: _exam,
                  label: const Text('Assessment'),
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(
                      value: 'Unit Test 1',
                      label: 'Unit Test 1',
                    ),
                    DropdownMenuEntry(
                      value: 'Unit Test 2',
                      label: 'Unit Test 2',
                    ),
                    DropdownMenuEntry(value: 'Mid Term', label: 'Mid Term'),
                  ],
                  onSelected: (v) => setState(() => _exam = v ?? _exam),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownMenu<String>(
                  initialSelection: _subject,
                  label: const Text('Subject'),
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(
                      value: 'Mathematics',
                      label: 'Mathematics',
                    ),
                    DropdownMenuEntry(value: 'Science', label: 'Science'),
                  ],
                  onSelected: (v) => setState(() => _subject = v ?? _subject),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _scores.entries.map((e) {
              return GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        e.key,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    SizedBox(
                      width: 72,
                      child: TextField(
                        controller: e.value,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          suffixText: '/100',
                          isDense: true,
                          border: OutlineInputBorder(),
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
            onPressed: _saveMarks,
            icon: const Icon(Icons.save),
            label: const Text('Save Marks'),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Schedule
// ---------------------------------------------------------------------------

class TeacherScheduleScreen extends StatelessWidget {
  const TeacherScheduleScreen({super.key});

  static const _schedule = [
    ('Monday', '9:00 AM', '10-A', 'Mathematics', 'Room 204'),
    ('Monday', '11:00 AM', '10-B', 'Mathematics', 'Room 204'),
    ('Tuesday', '10:30 AM', '9-A', 'Mathematics', 'Room 112'),
    ('Wednesday', '9:00 AM', '10-A', 'Mathematics', 'Room 204'),
    ('Thursday', '1:00 PM', '10-B', 'Mathematics', 'Room 204'),
    ('Friday', '9:00 AM', '9-A', 'Mathematics', 'Room 112'),
  ];

  @override
  Widget build(BuildContext context) {
    final today = _schedule.where((s) => s.$1 == 'Monday').toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'Classes Today',
          value: '3',
          icon: Icons.class_,
          trend: 'Next: 10-A at 9:00 AM',
        ),
        const SizedBox(height: 16),
        Text('Today', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...today.map(
          (s) => _ScheduleTile(
            day: s.$1,
            time: s.$2,
            cls: s.$3,
            subject: s.$4,
            room: s.$5,
          ),
        ),
        const SizedBox(height: 16),
        Text('This Week', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ..._schedule.map(
          (s) => _ScheduleTile(
            day: s.$1,
            time: s.$2,
            cls: s.$3,
            subject: s.$4,
            room: s.$5,
          ),
        ),
      ],
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({
    required this.day,
    required this.time,
    required this.cls,
    required this.subject,
    required this.room,
  });

  final String day;
  final String time;
  final String cls;
  final String subject;
  final String room;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Text(
            time.split(' ').first,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text('$cls · $subject'),
        subtitle: Text('$day · $time · $room'),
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
    _ChatMessage(
      'Mrs. Sharma (Parent)',
      'Is Rohan present today?',
      false,
      '9:12 AM',
    ),
    _ChatMessage(
      'You',
      'Yes, Rohan is present. He participated well in class.',
      true,
      '9:15 AM',
    ),
    _ChatMessage(
      'Ananya Patel',
      'Ma\'am, can you share the homework for today?',
      false,
      '10:02 AM',
    ),
    _ChatMessage(
      'You',
      'Uploaded on the portal — Algebra Ch.5 worksheet.',
      true,
      '10:05 AM',
    ),
    _ChatMessage(
      'Principal Office',
      'Staff meeting at 3 PM in conference room.',
      false,
      '11:30 AM',
    ),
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
              DropdownMenuEntry(
                value: '10-A Parents Group',
                label: '10-A Parents Group',
              ),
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
                alignment: m.isMine
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                    ),
                    child: Column(
                      crossAxisAlignment: m.isMine
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        if (!m.isMine)
                          Text(
                            m.sender,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(m.text),
                        const SizedBox(height: 4),
                        Text(
                          m.time,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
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
                IconButton.filled(
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                ),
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
