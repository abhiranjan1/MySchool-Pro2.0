import 'package:edu_connect/core/services/cloud_functions_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:flutter/material.dart';

/// "Ask for help" — a bottom sheet opened from a homework list item that
/// lets the student ask the AI homework helper (functions/src/
/// homeworkHelper.ts) a question about that specific assignment. The
/// function is scoped to one homework item at a time and is instructed to
/// explain and give worked examples rather than hand over the graded
/// answer — this UI doesn't enforce that itself, the prompt server-side
/// does.
Future<void> showHomeworkHelperSheet(
  BuildContext context, {
  required HomeworkEntity homework,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => HomeworkHelperSheet(homework: homework),
  );
}

class HomeworkHelperSheet extends StatefulWidget {
  const HomeworkHelperSheet({super.key, required this.homework});

  final HomeworkEntity homework;

  @override
  State<HomeworkHelperSheet> createState() => _HomeworkHelperSheetState();
}

class _HomeworkHelperSheetState extends State<HomeworkHelperSheet> {
  final _controller = TextEditingController();
  bool _asking = false;
  String? _answer;
  String? _error;

  Future<void> _ask() async {
    final question = _controller.text.trim();
    if (question.isEmpty) return;
    setState(() {
      _asking = true;
      _answer = null;
      _error = null;
    });
    try {
      final answer = await CloudFunctionsService.instance.askHomeworkHelper(
        homeworkId: widget.homework.id,
        question: question,
      );
      if (!mounted) return;
      setState(() => _answer = answer);
    } on CloudFunctionsUnavailable catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not reach the homework helper — try again.');
    } finally {
      if (mounted) setState(() => _asking = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ask for help: ${widget.homework.title}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Explains the concept with a similar worked example — it won\'t just '
            'give you the final answer to hand in.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 3,
            maxLength: 1000,
            decoration: const InputDecoration(
              hintText: 'What are you stuck on?',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _ask(),
          ),
          const SizedBox(height: 4),
          FilledButton.icon(
            onPressed: _asking ? null : _ask,
            icon: _asking
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            label: Text(_asking ? 'Thinking…' : 'Ask'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: AppColors.error)),
          ],
          if (_answer != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Text(_answer!),
            ),
          ],
        ],
      ),
    );
  }
}
