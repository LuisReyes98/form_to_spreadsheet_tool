import 'package:excel_community/excel_community.dart';

import '../models/question.dart';

/// Builds a .xlsx workbook from [questions] and their [answers] map,
/// then triggers a browser download on Flutter web.
///
/// [answers] is keyed by [Question.id].
/// Returns true if the export succeeded.
bool exportToExcel(List<Question> questions, Map<String, dynamic> answers, {String fileName = 'form_answers.xlsx'}) {
  try {
    final excel = Excel.createExcel();

    // Remove the default 'Sheet1' that Excel.createExcel() inserts.
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != 'Answers') {
      excel.delete(defaultSheet);
    }

    final sheet = excel['Answers'];

    // Header row
    sheet.appendRow([TextCellValue('Question'), TextCellValue('Type'), TextCellValue('Answer')]);

    // Data rows
    for (final q in questions) {
      final raw = answers[q.id];
      final answerText = _formatAnswer(q, raw);
      sheet.appendRow([TextCellValue(q.title), TextCellValue(q.type.displayName), TextCellValue(answerText)]);
    }

    // On web this triggers a browser download and also returns the bytes.
    final result = excel.save(fileName: fileName);
    return result != null;
  } catch (e) {
    // ignore: avoid_print
    print('Excel export error: $e');
    return false;
  }
}

String _formatAnswer(Question question, dynamic raw) {
  if (raw == null) return '';
  switch (question.type) {
    case QuestionType.yesNo:
      return (raw as bool) ? 'Yes' : 'No';
    case QuestionType.multipleChoice:
    case QuestionType.text:
    case QuestionType.number:
      return raw.toString();
  }
}
