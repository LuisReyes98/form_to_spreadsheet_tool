import 'package:excel_community/excel_community.dart';

import '../models/question.dart';
import 'translations_store.dart';

/// Builds a .xlsx workbook from [questions] and their [answers] map,
/// then triggers a browser download on Flutter web.
///
/// [answers] is keyed by [Question.id].
/// Returns true if the export succeeded.
bool exportToExcel(
  List<Question> questions,
  Map<String, dynamic> answers,
  TranslationService t, {
  String fileName = 'form_answers.xlsx',
}) {
  try {
    final excel = Excel.createExcel();

    // Remove the default sheet that Excel.createExcel() inserts.
    final sheetName = t.tr('excel_sheet_name');
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.delete(defaultSheet);
    }

    final sheet = excel[sheetName];
    // sheet.cell(CellIndex.indexByString('A2')).cellStyle = CellStyle(bold: true, fontSize: 50);

    // Header row
    sheet.appendRow([
      TextCellValue(t.tr('excel_header_question')),
      TextCellValue(t.tr('excel_header_type')),
      TextCellValue(t.tr('excel_header_answer')),
    ]);

    sheet.setColumnAutoFit(0);
    sheet.setColumnAutoFit(1);
    sheet.setColumnAutoFit(2);

    // Data rows
    for (final q in questions) {
      final raw = answers[q.id];
      final answerText = _formatAnswer(q, raw, t);
      sheet.appendRow([TextCellValue(q.title), TextCellValue(t.tr(q.type.labelKey)), TextCellValue(answerText)]);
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

String _formatAnswer(Question question, dynamic raw, TranslationService t) {
  if (raw == null) return '';
  switch (question.type) {
    case QuestionType.yesNo:
      return (raw as bool) ? t.tr('excel_yes') : t.tr('excel_no');
    case QuestionType.multipleChoice:
    case QuestionType.text:
    case QuestionType.number:
      return raw.toString();
  }
}
