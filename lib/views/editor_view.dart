import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_store.dart';
import '../widgets/question_form_dialog.dart';

class EditorView extends StatelessWidget {
  const EditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: questionStore,
      builder: (context, _) {
        final questions = questionStore.questions;
        return Scaffold(
          body: questions.isEmpty
              ? _EmptyState()
              : ReorderableListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: questions.length,
                  onReorderItem: questionStore.reorder,
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    return _QuestionTile(
                      key: ValueKey(q.id),
                      question: q,
                      index: index,
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addQuestion(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Question'),
          ),
        );
      },
    );
  }

  Future<void> _addQuestion(BuildContext context) async {
    final result = await showQuestionFormDialog(context);
    if (result != null) {
      await questionStore.add(result);
    }
  }
}

class _EmptyState extends StatelessWidget {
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
            'No questions yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap "Add Question" to get started',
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

  const _QuestionTile({required this.question, required this.index, super.key});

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
        subtitle: Text(question.type.displayName),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Type badge
            _TypeBadge(type: question.type),
            // Edit
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit question',
              onPressed: () => _editQuestion(context),
            ),
            // Delete
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete question',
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
    if (result != null) {
      await questionStore.update(result.copyWith(id: question.id));
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete question?'),
        content: Text('"${question.title}" will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await questionStore.removeAt(index);
    }
  }
}

class _TypeBadge extends StatelessWidget {
  final QuestionType type;
  const _TypeBadge({required this.type});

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
      label: Text(type.displayName),
      labelStyle: Theme.of(context).textTheme.labelSmall,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
