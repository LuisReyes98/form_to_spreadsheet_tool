import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/forms.dart';
import '../models/question.dart';

class FormStore extends ChangeNotifier {
  static const _storageKey = 'form_storage_v2';
  static const _formCounterKey = 'form_id_counter';
  static const _questionCounterKey = 'question_id_counter';

  final List<QuestionForm> _forms = [];
  String? _selectedFormId;
  int _formCounter = 0;
  int _questionCounter = 0;

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<QuestionForm> get forms => List.unmodifiable(_forms);

  String? get selectedFormId => _selectedFormId;

  QuestionForm? get currentForm {
    if (_selectedFormId == null) return null;
    try {
      return _forms.firstWhere((f) => f.id == _selectedFormId);
    } catch (_) {
      return null;
    }
  }

  List<Question> get currentQuestions => currentForm?.questions ?? const [];

  Map<String, dynamic> currentAnswers = {};

  Future<void> setCurrentAnswers(Map<String, dynamic> answers) async {
    currentAnswers = answers;
    notifyListeners();
  }

  Future<void> updateCurrentAnswer(String questionId, dynamic answer) async {
    currentAnswers[questionId] = answer;
    // notifyListeners();
  }

  Future<void> clearCurrentAnswers() async {
    currentAnswers.clear();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Load / Persist
  // ---------------------------------------------------------------------------

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _formCounter = prefs.getInt(_formCounterKey) ?? 0;
    _questionCounter = prefs.getInt(_questionCounterKey) ?? 0;

    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final storage = FormStorage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      _forms
        ..clear()
        ..addAll(storage.forms);
      // Restore last selected form (first form as fallback)
      final savedId = prefs.getString('selected_form_id');
      if (savedId != null && _forms.any((f) => f.id == savedId)) {
        _selectedFormId = savedId;
      } else if (_forms.isNotEmpty) {
        _selectedFormId = _forms.first.id;
      }
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(FormStorage(forms: _forms).toJson()));
    await prefs.setInt(_formCounterKey, _formCounter);
    await prefs.setInt(_questionCounterKey, _questionCounter);
    if (_selectedFormId != null) {
      await prefs.setString('selected_form_id', _selectedFormId!);
    }
  }

  // ---------------------------------------------------------------------------
  // Form mutators
  // ---------------------------------------------------------------------------

  String _nextFormId() => 'f${++_formCounter}';
  String _nextQuestionId() => 'q${++_questionCounter}';

  Future<void> addForm(String title) async {
    final form = QuestionForm(id: _nextFormId(), title: title.trim(), questions: []);
    _forms.add(form);
    _selectedFormId ??= form.id;
    notifyListeners();
    await _persist();
  }

  Future<void> renameForm(String formId, String newTitle) async {
    final index = _forms.indexWhere((f) => f.id == formId);
    if (index == -1) return;
    _forms[index] = _forms[index].copyWith(title: newTitle.trim());
    notifyListeners();
    await _persist();
  }

  Future<void> deleteForm(String formId) async {
    _forms.removeWhere((f) => f.id == formId);
    if (_selectedFormId == formId) {
      _selectedFormId = _forms.isNotEmpty ? _forms.first.id : null;
    }
    notifyListeners();
    await _persist();
  }

  void selectForm(String formId) {
    if (_selectedFormId == formId) return;
    _selectedFormId = formId;
    currentAnswers.clear();

    notifyListeners();
    _persist();
  }

  // ---------------------------------------------------------------------------
  // Question mutators (operate on the currently selected form)
  // ---------------------------------------------------------------------------

  Future<void> addQuestion(Question question) async {
    final form = currentForm;
    if (form == null) return;
    final q = question.copyWith(id: _nextQuestionId());
    _updateCurrentForm(form.copyWith(questions: [...form.questions, q]));
    await _persist();
  }

  Future<void> updateQuestion(Question question) async {
    final form = currentForm;
    if (form == null) return;
    final updated = form.questions.map((q) => q.id == question.id ? question : q).toList();
    _updateCurrentForm(form.copyWith(questions: updated));
    await _persist();
  }

  Future<void> removeQuestionAt(int index) async {
    final form = currentForm;
    if (form == null) return;
    final updated = List<Question>.of(form.questions)..removeAt(index);
    _updateCurrentForm(form.copyWith(questions: updated));
    await _persist();
  }

  Future<void> reorderQuestions(int oldIndex, int newIndex) async {
    final form = currentForm;
    if (form == null) return;
    final updated = List<Question>.of(form.questions);
    // onReorderItem already adjusts newIndex for the removed item.
    final item = updated.removeAt(oldIndex);
    updated.insert(newIndex, item);
    _updateCurrentForm(form.copyWith(questions: updated));
    await _persist();
  }

  void _updateCurrentForm(QuestionForm updated) {
    final index = _forms.indexWhere((f) => f.id == updated.id);
    if (index == -1) return;
    _forms[index] = updated;
    notifyListeners();
  }
}
