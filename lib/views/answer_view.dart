import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/question.dart';
import '../services/excel_export.dart';
import '../services/question_store.dart';

class AnswerView extends StatefulWidget {
  const AnswerView({super.key});

  @override
  State<AnswerView> createState() => _AnswerViewState();
}

class _AnswerViewState extends State<AnswerView> {
  /// Answers keyed by Question.id.
  final Map<String, dynamic> _answers = {};

  /// TextEditingControllers for text/number questions.
  final Map<String, TextEditingController> _textCtrls = {};

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctrlFor(String id) {
    return _textCtrls.putIfAbsent(id, () {
      final ctrl = TextEditingController(text: _answers[id]?.toString() ?? '');
      ctrl.addListener(() => _answers[id] = ctrl.text);
      return ctrl;
    });
  }

  void _export() {
    final questions = questionStore.questions;
    if (questions.isEmpty) {
      _showSnack('No questions to export');
      return;
    }
    final ok = exportToExcel(questions, _answers);
    _showSnack(ok ? 'Exported! Check your downloads.' : 'Export failed — see console.');
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: questionStore,
      builder: (context, _) {
        final questions = questionStore.questions;
        return Scaffold(
          body: questions.isEmpty
              ? _EmptyAnswerState()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                  itemCount: questions.length,
                  itemBuilder: (context, i) => _QuestionAnswerCard(
                    question: questions[i],
                    answers: _answers,
                    ctrlFor: _ctrlFor,
                    onChanged: () => setState(() {}),
                  ),
                ),
          floatingActionButton: questions.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: _export,
                  icon: const Icon(Icons.download),
                  label: const Text('Export to Excel'),
                ),
        );
      },
    );
  }
}

class _EmptyAnswerState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 72,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No questions to answer',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Go to the Questions tab to create some first',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Per-question answer card
// ---------------------------------------------------------------------------

class _QuestionAnswerCard extends StatelessWidget {
  final Question question;
  final Map<String, dynamic> answers;
  final TextEditingController Function(String id) ctrlFor;
  final VoidCallback onChanged;

  const _QuestionAnswerCard({
    required this.question,
    required this.answers,
    required this.ctrlFor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildInput(context),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(BuildContext context) {
    switch (question.type) {
      case QuestionType.text:
        return TextField(
          controller: ctrlFor(question.id),
          decoration: const InputDecoration(
            hintText: 'Your answer…',
            border: OutlineInputBorder(),
          ),
          minLines: 1,
          maxLines: 4,
        );

      case QuestionType.number:
        return TextField(
          controller: ctrlFor(question.id),
          decoration: const InputDecoration(
            hintText: '0',
            border: OutlineInputBorder(),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
          ],
        );

      case QuestionType.yesNo:
        final current = answers[question.id] as bool?;
        return _YesNoInput(
          value: current,
          onChanged: (val) {
            answers[question.id] = val;
            onChanged();
          },
        );

      case QuestionType.multipleChoice:
        final current = answers[question.id] as String?;
        return _MultiChoiceInput(
          options: question.options,
          value: current,
          onChanged: (val) {
            answers[question.id] = val;
            onChanged();
          },
        );
    }
  }
}

class _YesNoInput extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool> onChanged;

  const _YesNoInput({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      segments: const [
        ButtonSegment(value: true, label: Text('Yes'), icon: Icon(Icons.check)),
        ButtonSegment(value: false, label: Text('No'), icon: Icon(Icons.close)),
      ],
      selected: value != null ? {value!} : {},
      emptySelectionAllowed: true,
      onSelectionChanged: (set) {
        if (set.isNotEmpty) onChanged(set.first);
      },
    );
  }
}

class _MultiChoiceInput extends StatelessWidget {
  final List<String> options;
  final String? value;
  final ValueChanged<String> onChanged;

  const _MultiChoiceInput({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return const Text('No options defined for this question.');
    }
    return RadioGroup<String>(
      groupValue: value,
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      child: Column(
        children: options.map((opt) {
          return RadioListTile<String>(
            title: Text(opt),
            value: opt,
            dense: true,
            contentPadding: EdgeInsets.zero,
          );
        }).toList(),
      ),
    );
  }
}
