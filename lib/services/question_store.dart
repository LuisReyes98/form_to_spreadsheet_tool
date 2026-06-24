import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/question.dart';

class QuestionStore extends ChangeNotifier {
  static const _prefsKey = 'questions_v1';
  static const _counterKey = 'questions_id_counter';

  final List<Question> _questions = [];
  int _idCounter = 0;

  List<Question> get questions => List.unmodifiable(_questions);

  // ---------------------------------------------------------------------------
  // Load / Persist
  // ---------------------------------------------------------------------------

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _idCounter = prefs.getInt(_counterKey) ?? 0;

    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _questions.clear();
      _questions.addAll(list.map((e) => Question.fromJson(e as Map<String, dynamic>)));
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_questions.map((q) => q.toJson()).toList());
    await prefs.setString(_prefsKey, encoded);
    await prefs.setInt(_counterKey, _idCounter);
  }

  // ---------------------------------------------------------------------------
  // Mutators
  // ---------------------------------------------------------------------------

  String _nextId() {
    _idCounter++;
    return 'q$_idCounter';
  }

  Future<void> add(Question question) async {
    final q = question.copyWith(id: _nextId());
    _questions.add(q);
    notifyListeners();
    await _persist();
  }

  Future<void> update(Question question) async {
    final index = _questions.indexWhere((q) => q.id == question.id);
    if (index == -1) return;
    _questions[index] = question;
    notifyListeners();
    await _persist();
  }

  Future<void> removeAt(int index) async {
    if (index < 0 || index >= _questions.length) return;
    _questions.removeAt(index);
    notifyListeners();
    await _persist();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    // onReorderItem already adjusts newIndex for the removed item.
    final item = _questions.removeAt(oldIndex);
    _questions.insert(newIndex, item);
    notifyListeners();
    await _persist();
  }
}

/// Singleton instance shared by both views.
final questionStore = QuestionStore();
