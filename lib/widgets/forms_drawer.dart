import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/question_store.dart';
import '../services/translations_store.dart';

class FormsDrawer extends StatelessWidget {
  const FormsDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TranslationService>();
    final store = context.watch<FormStore>();
    final forms = store.forms;
    final selectedId = store.selectedFormId;

    String formCountLabel() {
      if (forms.length == 1) return t.tr('drawer_form_count_one');
      return t.tr('drawer_form_count_many', [forms.length.toString()]);
    }

    String questionCountLabel(int count) {
      if (count == 1) return t.tr('drawer_question_count_one');
      return t.tr('drawer_question_count_many', [count.toString()]);
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.folder_special_outlined,
                    size: 36,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.tr('drawer_title'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                  ),
                  Text(
                    formCountLabel(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                  ),
                ],
              ),
            ),

            // Form list
            Expanded(
              child: forms.isEmpty
                  ? Center(
                      child: Text(
                        t.tr('no_forms'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: forms.length,
                      itemBuilder: (context, i) {
                        final form = forms[i];
                        final isSelected = form.id == selectedId;
                        return ListTile(
                          selected: isSelected,
                          selectedTileColor: Theme.of(context)
                              .colorScheme
                              .primaryContainer
                              .withValues(alpha: 0.4),
                          leading: Icon(
                            isSelected ? Icons.folder_open : Icons.folder_outlined,
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                          title: Text(form.title),
                          subtitle: Text(questionCountLabel(form.questions.length)),
                          onTap: () {
                            context.read<FormStore>().selectForm(form.id);
                            Navigator.of(context).pop();
                          },
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                tooltip: t.tr('rename'),
                                onPressed: () =>
                                    _renameForm(context, t, form.id, form.title),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20),
                                tooltip: t.tr('delete'),
                                color: Theme.of(context).colorScheme.error,
                                onPressed: () =>
                                    _deleteForm(context, t, form.id, form.title),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            const Divider(height: 1),

            // Language switcher
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.language,
                      size: 20, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(width: 8),
                  Text(
                    t.tr('language_section'),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const Spacer(),
                  SegmentedButton<String>(
                    segments: TranslationService.supportedLanguages.entries
                        .map((e) => ButtonSegment(
                              value: e.key,
                              label: Text(e.key.toUpperCase()),
                              tooltip: e.value,
                            ))
                        .toList(),
                    selected: {t.currentLanguage},
                    onSelectionChanged: (set) =>
                        context.read<TranslationService>().setLanguage(set.first),
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Add form button
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(t.tr('new_form')),
              onTap: () => _createForm(context, t),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createForm(BuildContext context, TranslationService t) async {
    final title = await _promptTitle(
      context,
      t,
      dialogTitle: t.tr('new_form_dialog_title'),
      hint: t.tr('form_title_hint'),
    );
    if (title != null && context.mounted) {
      await context.read<FormStore>().addForm(title);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _renameForm(
      BuildContext context, TranslationService t, String formId, String current) async {
    final title = await _promptTitle(
      context,
      t,
      dialogTitle: t.tr('rename_form_dialog_title'),
      initialValue: current,
    );
    if (title != null && context.mounted) {
      await context.read<FormStore>().renameForm(formId, title);
    }
  }

  Future<void> _deleteForm(
      BuildContext context, TranslationService t, String formId, String formTitle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.tr('delete_form_dialog_title')),
        content: Text(t.tr('delete_form_content', [formTitle])),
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
      await context.read<FormStore>().deleteForm(formId);
    }
  }

  Future<String?> _promptTitle(
    BuildContext context,
    TranslationService t, {
    required String dialogTitle,
    String? initialValue,
    String? hint,
  }) {
    final ctrl = TextEditingController(text: initialValue);
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(dialogTitle),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            labelText: t.tr('form_title_label'),
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
          textInputAction: TextInputAction.done,
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) Navigator.of(context).pop(v.trim());
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t.tr('cancel')),
          ),
          FilledButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.isNotEmpty) Navigator.of(context).pop(v);
            },
            child: Text(t.tr('save')),
          ),
        ],
      ),
    );
  }
}
