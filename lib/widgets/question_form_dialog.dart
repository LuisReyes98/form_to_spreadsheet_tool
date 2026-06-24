import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../services/translations_store.dart';

/// Opens an AlertDialog to create or edit a [Question].
/// Returns the completed [Question], or `null` if the user cancelled.
Future<Question?> showQuestionFormDialog(
  BuildContext context, {
  Question? existing,
}) {
  return showDialog<Question>(
    context: context,
    builder: (_) => _QuestionFormDialog(existing: existing),
  );
}

class _QuestionFormDialog extends StatefulWidget {
  final Question? existing;
  const _QuestionFormDialog({this.existing});

  @override
  State<_QuestionFormDialog> createState() => _QuestionFormDialogState();
}

class _QuestionFormDialogState extends State<_QuestionFormDialog> {
  late final TextEditingController _titleCtrl;
  late QuestionType _type;
  late List<String> _options;
  final List<TextEditingController> _optionCtrls = [];
  String? _titleError;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _type = widget.existing?.type ?? QuestionType.text;
    _options = List.of(widget.existing?.options ?? []);
    _syncOptionControllers();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    for (final c in _optionCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncOptionControllers() {
    while (_optionCtrls.length > _options.length) {
      _optionCtrls.removeLast().dispose();
    }
    while (_optionCtrls.length < _options.length) {
      _optionCtrls.add(
        TextEditingController(text: _options[_optionCtrls.length]),
      );
    }
    for (var i = 0; i < _optionCtrls.length; i++) {
      if (_optionCtrls[i].text != _options[i]) {
        _optionCtrls[i].text = _options[i];
      }
    }
  }

  void _onTypeChanged(QuestionType? value) {
    if (value == null) return;
    setState(() {
      _type = value;
      if (_type == QuestionType.multipleChoice && _options.isEmpty) {
        _options = ['', ''];
        _syncOptionControllers();
      }
    });
  }

  void _addOption() {
    setState(() {
      _options.add('');
      _optionCtrls.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    setState(() {
      _options.removeAt(index);
      _optionCtrls.removeAt(index).dispose();
    });
  }

  bool _validate(TranslationService t) {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = t.tr('question_title_label'));
      return false;
    }
    if (_type == QuestionType.multipleChoice) {
      final nonEmpty =
          _optionCtrls.where((c) => c.text.trim().isNotEmpty).length;
      if (nonEmpty < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.tr('min_options_error'))),
        );
        return false;
      }
    }
    setState(() => _titleError = null);
    return true;
  }

  void _submit(TranslationService t) {
    if (!_validate(t)) return;

    final title = _titleCtrl.text.trim();
    final options = _type == QuestionType.multipleChoice
        ? _optionCtrls
            .map((c) => c.text.trim())
            .where((o) => o.isNotEmpty)
            .toList()
        : <String>[];

    Navigator.of(context).pop(Question(
      id: widget.existing?.id ?? '',
      title: title,
      type: _type,
      options: options,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TranslationService>();
    final isEditing = widget.existing != null;

    return AlertDialog(
      title: Text(
        isEditing ? t.tr('edit_question_dialog_title') : t.tr('new_question_dialog_title'),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title
            TextField(
              controller: _titleCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: t.tr('question_title_label'),
                errorText: _titleError,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Type dropdown
            InputDecorator(
              decoration: InputDecoration(
                labelText: t.tr('question_type_label'),
                border: const OutlineInputBorder(),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              child: DropdownButton<QuestionType>(
                value: _type,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: QuestionType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(t.tr(type.labelKey)),
                  );
                }).toList(),
                onChanged: _onTypeChanged,
              ),
            ),

            // Options editor (only for multipleChoice)
            if (_type == QuestionType.multipleChoice) ...[
              const SizedBox(height: 16),
              Text(
                t.tr('options_section'),
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              ..._optionCtrls.asMap().entries.map((entry) {
                final i = entry.key;
                final ctrl = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          decoration: InputDecoration(
                            labelText: t.tr('option_label', ['${i + 1}']),
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Colors.red,
                        tooltip: t.tr('remove_option'),
                        onPressed: _optionCtrls.length > 2
                            ? () => _removeOption(i)
                            : null,
                      ),
                    ],
                  ),
                );
              }),
              TextButton.icon(
                onPressed: _addOption,
                icon: const Icon(Icons.add),
                label: Text(t.tr('add_option')),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.tr('cancel')),
        ),
        FilledButton(
          onPressed: () => _submit(t),
          child: Text(isEditing ? t.tr('save') : t.tr('add')),
        ),
      ],
    );
  }
}
