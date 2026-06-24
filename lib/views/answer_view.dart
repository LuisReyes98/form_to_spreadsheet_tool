import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../services/excel_export.dart';
import '../services/question_store.dart';
import '../services/translations_store.dart';

class AnswerView extends StatefulWidget {
  const AnswerView({super.key});

  @override
  State<AnswerView> createState() => _AnswerViewState();
}

class _AnswerViewState extends State<AnswerView> {
  String? _lastFormId;
  final Map<String, TextEditingController> _textCtrls = {};

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _clearAnswersIfFormChanged(String? currentFormId, FormStore? store) {
    debugPrint('Current form ID: $currentFormId, last form ID: $_lastFormId');
    if (currentFormId == _lastFormId) return;
    _lastFormId = currentFormId;
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    _textCtrls.clear();
  }

  void _clearAnswersFromStore(FormStore? store) {
    store?.clearCurrentAnswers();
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    _textCtrls.clear();
  }

  TextEditingController _ctrlFor(String id, FormStore store) {
    return _textCtrls.putIfAbsent(id, () {
      final ctrl = TextEditingController(text: store.currentAnswers[id]?.toString() ?? '');
      ctrl.addListener(() {
        store.updateCurrentAnswer(id, ctrl.text);
      });
      return ctrl;
    });
  }

  void _export(TranslationService t) {
    final formStore = context.read<FormStore>();
    final questions = formStore.currentQuestions;
    if (questions.isEmpty) {
      _showSnack(t.tr('no_questions_to_export'));
      return;
    }
    debugPrint('Exporting ${formStore.currentAnswers} questions to Excel...');
    final formTitle = formStore.currentForm?.title ?? 'form';
    final safeName = formTitle.replaceAll(RegExp(r'[^\w\s]'), '').trim();
    final ok = exportToExcel(questions, formStore.currentAnswers, t, fileName: '${safeName}_answers.xlsx');
    _showSnack(ok ? t.tr('export_success') : t.tr('export_failure'));
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TranslationService>();
    final store = context.watch<FormStore>();
    final questions = store.currentQuestions;

    final Map<String, dynamic> currentAnswers = store.currentAnswers;
    _clearAnswersIfFormChanged(store.currentForm?.id, store);

    return Scaffold(
      body: questions.isEmpty
          ? _EmptyAnswerState(t: t)
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
              itemCount: questions.length,
              itemBuilder: (context, i) => _QuestionAnswerCard(
                question: questions[i],
                answers: currentAnswers,
                ctrlFor: (id) => _ctrlFor(id, store),
                onChanged: () => setState(() {}),
                t: t,
              ),
            ),
      floatingActionButton: questions.isEmpty
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                FloatingActionButton.extended(
                  backgroundColor: Theme.of(context).colorScheme.errorContainer,
                  onPressed: () => _clearAnswersFromStore(store),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(t.tr('clear_form')),
                ),
                FloatingActionButton.extended(
                  onPressed: () => _export(t),
                  icon: const Icon(Icons.download),
                  label: Text(t.tr('export_excel')),
                ),
              ],
            ),
    );
  }
}

class _EmptyAnswerState extends StatelessWidget {
  final TranslationService t;
  const _EmptyAnswerState({required this.t});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.assignment_outlined, size: 72, color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text(
            t.tr('no_questions_answer'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(height: 8),
          Text(
            t.tr('no_questions_answer_hint'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
        ],
      ),
    );
  }
}

class _QuestionAnswerCard extends StatelessWidget {
  final Question question;
  final Map<String, dynamic> answers;
  final TextEditingController Function(String id) ctrlFor;
  final VoidCallback onChanged;
  final TranslationService t;

  const _QuestionAnswerCard({
    required this.question,
    required this.answers,
    required this.ctrlFor,
    required this.onChanged,
    required this.t,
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
            Text(question.title, style: Theme.of(context).textTheme.titleMedium),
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
          decoration: InputDecoration(hintText: t.tr('text_answer_hint'), border: const OutlineInputBorder()),
          minLines: 1,
          maxLines: 4,
        );

      case QuestionType.number:
        return TextField(
          controller: ctrlFor(question.id),
          decoration: InputDecoration(hintText: t.tr('number_answer_hint'), border: const OutlineInputBorder()),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))],
        );

      case QuestionType.yesNo:
        final current = answers[question.id] as bool?;
        return _YesNoInput(
          value: current,
          yesLabel: t.tr('yes'),
          noLabel: t.tr('no'),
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
          noOptionsMessage: t.tr('no_options'),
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
  final String yesLabel;
  final String noLabel;
  final ValueChanged<bool> onChanged;

  const _YesNoInput({required this.value, required this.yesLabel, required this.noLabel, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      segments: [
        ButtonSegment(value: true, label: Text(yesLabel), icon: const Icon(Icons.check)),
        ButtonSegment(value: false, label: Text(noLabel), icon: const Icon(Icons.close)),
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
  final String noOptionsMessage;
  final ValueChanged<String> onChanged;

  const _MultiChoiceInput({
    required this.options,
    required this.value,
    required this.noOptionsMessage,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return Text(noOptionsMessage);
    return RadioGroup<String>(
      groupValue: value,
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      child: Column(
        children: options.map((opt) {
          return RadioListTile<String>(title: Text(opt), value: opt, dense: true, contentPadding: EdgeInsets.zero);
        }).toList(),
      ),
    );
  }
}
