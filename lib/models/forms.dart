import 'package:form_to_excel_tool/models/question.dart';

class FormStorage {
  final List<QuestionForm> forms;
  FormStorage({required this.forms});

  Map<String, dynamic> toJson() => {'forms': forms.map((f) => f.toJson()).toList()};

  factory FormStorage.fromJson(Map<String, dynamic> json) {
    final formsJson = json['forms'] as List<dynamic>? ?? [];
    return FormStorage(forms: formsJson.map((f) => QuestionForm.fromJson(f as Map<String, dynamic>)).toList());
  }
}

class QuestionForm {
  final String id;
  final String title;
  final List<Question> questions;

  QuestionForm({required this.id, required this.title, required this.questions});

  QuestionForm copyWith({String? id, String? title, List<Question>? questions}) {
    return QuestionForm(id: id ?? this.id, title: title ?? this.title, questions: questions ?? this.questions);
  }

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'questions': questions.map((q) => q.toJson()).toList()};

  factory QuestionForm.fromJson(Map<String, dynamic> json) {
    final questionsJson = json['questions'] as List<dynamic>? ?? [];
    return QuestionForm(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      questions: questionsJson.map((q) => Question.fromJson(q as Map<String, dynamic>)).toList(),
    );
  }
}
