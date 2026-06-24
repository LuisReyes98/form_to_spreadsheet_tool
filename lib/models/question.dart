enum QuestionType {
  text,
  number,
  yesNo,
  multipleChoice;

  String get displayName {
    switch (this) {
      case QuestionType.text:
        return 'Text';
      case QuestionType.number:
        return 'Number';
      case QuestionType.yesNo:
        return 'Yes / No';
      case QuestionType.multipleChoice:
        return 'Multiple Choice';
    }
  }
}

class Question {
  final String id;
  final String title;
  final QuestionType type;
  final List<String> options; // only used for multipleChoice

  const Question({
    required this.id,
    required this.title,
    required this.type,
    this.options = const [],
  });

  Question copyWith({
    String? id,
    String? title,
    QuestionType? type,
    List<String>? options,
  }) {
    return Question(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      options: options ?? this.options,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type.name,
        'options': options,
      };

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      title: json['title'] as String,
      type: QuestionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => QuestionType.text,
      ),
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
