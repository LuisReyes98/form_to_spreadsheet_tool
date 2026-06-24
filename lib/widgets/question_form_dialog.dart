import 'package:flutter/material.dart';

import '../models/question.dart';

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
    // Dispose extras
    while (_optionCtrls.length > _options.length) {
      _optionCtrls.removeLast().dispose();
    }
    // Add missing
    while (_optionCtrls.length < _options.length) {
      _optionCtrls.add(
        TextEditingController(text: _options[_optionCtrls.length]),
      );
    }
    // Sync text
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

  bool _validate() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Title cannot be empty');
      return false;
    }
    if (_type == QuestionType.multipleChoice) {
      final opts = _optionCtrls.map((c) => c.text.trim()).toList();
      final nonEmpty = opts.where((o) => o.isNotEmpty).toList();
      if (nonEmpty.length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add at least 2 non-empty options')),
        );
        return false;
      }
    }
    setState(() => _titleError = null);
    return true;
  }

  void _submit() {
    if (!_validate()) return;

    final title = _titleCtrl.text.trim();
    final options = _type == QuestionType.multipleChoice
        ? _optionCtrls.map((c) => c.text.trim()).where((o) => o.isNotEmpty).toList()
        : <String>[];

    final question = Question(
      id: widget.existing?.id ?? '', // id assigned by the store on add
      title: title,
      type: _type,
      options: options,
    );
    Navigator.of(context).pop(question);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit Question' : 'New Question'),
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
                labelText: 'Question title',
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
              decoration: const InputDecoration(
                labelText: 'Question type',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              child: DropdownButton<QuestionType>(
                value: _type,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: QuestionType.values.map((t) {
                  return DropdownMenuItem(value: t, child: Text(t.displayName));
                }).toList(),
                onChanged: _onTypeChanged,
              ),
            ),

            // Options editor (only for multipleChoice)
            if (_type == QuestionType.multipleChoice) ...[
              const SizedBox(height: 16),
              Text(
                'Options',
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
                            labelText: 'Option ${i + 1}',
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Colors.red,
                        tooltip: 'Remove option',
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
                label: const Text('Add option'),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
