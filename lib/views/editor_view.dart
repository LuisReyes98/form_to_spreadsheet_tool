import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../services/question_store.dart';
import '../services/translations_store.dart';
import '../widgets/question_form_dialog.dart';

class EditorView extends StatelessWidget {
  const EditorView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TranslationService>();
    final questions = context.watch<FormStore>().currentQuestions;
    return Scaffold(
      body: questions.isEmpty
          ? _EmptyState(t: t)
          : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: questions.length,
              onReorderItem: (oldIndex, newIndex) =>
                  context.read<FormStore>().reorderQuestions(oldIndex, newIndex),
              itemBuilder: (context, index) {
                final q = questions[index];
                return _QuestionTile(
                  key: ValueKey(q.id),
                  question: q,
                  index: index,
                  t: t,
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addQuestion(context),
        icon: const Icon(Icons.add),
        label: Text(t.tr('add_question')),
      ),
    );
  }

  Future<void> _addQuestion(BuildContext context) async {
    final result = await showQuestionFormDialog(context);
    if (result != null && context.mounted) {
      await context.read<FormStore>().addQuestion(result);
    }
  }
}

class _EmptyState extends StatelessWidget {
  final TranslationService t;
  const _EmptyState({required this.t});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.quiz_outlined,
            size: 72,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            t.tr('no_questions'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            t.tr('no_questions_hint'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
        ],
      ),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  final Question question;
  final int index;
  final TranslationService t;

  const _QuestionTile({
    required this.question,
    required this.index,
    required this.t,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: ReorderableDragStartListener(
          index: index,
          child: const Icon(Icons.drag_handle),
        ),
        title: Text(question.title),
        subtitle: Text(t.tr(question.type.labelKey)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TypeBadge(type: question.type, t: t),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: t.tr('edit_question_tooltip'),
              onPressed: () => _editQuestion(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: t.tr('delete_question_tooltip'),
              color: Theme.of(context).colorScheme.error,
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editQuestion(BuildContext context) async {
    final result = await showQuestionFormDialog(context, existing: question);
    if (result != null && context.mounted) {
      await context.read<FormStore>().updateQuestion(result.copyWith(id: question.id));
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.tr('delete_question_title')),
        content: Text(t.tr('delete_question_content', [question.title])),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(t.tr('delete')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<FormStore>().removeQuestionAt(index);
    }
  }
}

class _TypeBadge extends StatelessWidget {
  final QuestionType type;
  final TranslationService t;
  const _TypeBadge({required this.type, required this.t});

  static const _icons = {
    QuestionType.text: Icons.text_fields,
    QuestionType.number: Icons.pin,
    QuestionType.yesNo: Icons.toggle_on_outlined,
    QuestionType.multipleChoice: Icons.list,
  };

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(_icons[type], size: 16),
      label: Text(t.tr(type.labelKey)),
      labelStyle: Theme.of(context).textTheme.labelSmall,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
