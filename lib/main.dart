import 'package:flutter/material.dart';

import 'services/question_store.dart';
import 'views/answer_view.dart';
import 'views/editor_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await questionStore.load();
  runApp(const FormToExcelApp());
}

class FormToExcelApp extends StatelessWidget {
  const FormToExcelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form to Excel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const _AppShell(),
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Form to Excel'),
          centerTitle: false,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.edit_note), text: 'Questions'),
              Tab(icon: Icon(Icons.assignment), text: 'Answer'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            EditorView(),
            AnswerView(),
          ],
        ),
      ),
    );
  }
}
