import 'package:flutter/material.dart';
import 'package:form_to_excel_tool/models/forms.dart';
import 'package:form_to_excel_tool/utils/colors.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'services/question_store.dart';
import 'services/translations_store.dart';
import 'views/answer_view.dart';
import 'views/editor_view.dart';
import 'widgets/forms_drawer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = FormStore();
  final t = TranslationService();
  await Future.wait([store.load(), t.load()]);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<FormStore>.value(value: store),
        ChangeNotifierProvider<TranslationService>.value(value: t),
      ],
      child: const FormToExcelApp(),
    ),
  );
}

class FormToExcelApp extends StatelessWidget {
  const FormToExcelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TranslationService>();
    return MaterialApp(
      title: t.tr('app_title'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), useMaterial3: true),
      home: const _AppShell(),
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell();

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TranslationService>();
    final QuestionForm? currentForm = context.watch<FormStore>().currentForm;
    final title = currentForm?.title ?? t.tr('app_title');
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(color: validateColorFromSurface(theme.primaryColor)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(color: validateColorFromSurface(theme.primaryColor)),
              ),
              TextButton(
                onPressed: () {
                  launchUrl(Uri.parse('https://www.luisrogelioreyes.com/about'));
                },
                child: Text(
                  t.tr('developed_by'),
                  style: theme.textTheme.bodySmall?.copyWith(color: validateColorFromSurface(theme.primaryColor)),
                ),
              ),
              TextButton(
                onPressed: () {
                  launchUrl(Uri.parse('https://github.com/LuisReyes98/form_to_spreadsheet_tool'));
                },
                child: Text(
                  t.tr('github_repo'),
                  style: theme.textTheme.bodySmall?.copyWith(color: validateColorFromSurface(theme.primaryColor)),
                ),
              ),
            ],
          ),
          centerTitle: false,
          backgroundColor: theme.primaryColor,
          bottom: TabBar(
            labelColor: validateColorFromSurface(theme.primaryColor),
            unselectedLabelColor: validateColorFromSurface(theme.primaryColor).withValues(alpha: 0.6),
            tabs: [
              Tab(icon: const Icon(Icons.edit_note), text: t.tr('tab_questions')),
              Tab(icon: const Icon(Icons.assignment), text: t.tr('tab_answer')),
            ],
          ),
        ),
        drawer: const FormsDrawer(),
        body: currentForm == null ? _NoFormSelected(t: t) : const TabBarView(children: [EditorView(), AnswerView()]),
      ),
    );
  }
}

class _NoFormSelected extends StatelessWidget {
  final TranslationService t;
  const _NoFormSelected({required this.t});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.folder_open_outlined, size: 72, color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text(
            t.tr('no_form_selected'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(height: 8),
          Text(
            t.tr('no_form_selected_hint'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu),
            label: Text(t.tr('open_forms')),
          ),
        ],
      ),
    );
  }
}
