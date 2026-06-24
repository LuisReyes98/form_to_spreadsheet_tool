import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TranslationService extends ChangeNotifier {
  static const _prefsKey = 'app_language';
  static const defaultLanguage = 'en';

  static const supportedLanguages = {'en': 'English', 'es': 'Español'};

  String _currentLanguage = defaultLanguage;
  String get currentLanguage => _currentLanguage;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    if (saved != null && supportedLanguages.containsKey(saved)) {
      _currentLanguage = saved;
    }
  }

  Future<void> setLanguage(String code) async {
    if (code == _currentLanguage || !supportedLanguages.containsKey(code)) return;
    _currentLanguage = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, code);
  }

  /// Translate [key]. Optionally pass [args] to replace `%s` placeholders
  /// in order: the first `%s` is replaced by `args[0]`, etc.
  String tr(String key, [List<String> args = const []]) {
    String value = _translations[_currentLanguage]?[key] ?? _translations[defaultLanguage]?[key] ?? key;
    for (final arg in args) {
      value = value.replaceFirst('%s', arg);
    }
    return value;
  }

  // ---------------------------------------------------------------------------
  // Translation table
  // ---------------------------------------------------------------------------

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      // App shell
      'app_title': 'Form to Excel',
      'tab_questions': 'Questions',
      'tab_answer': 'Answer',
      'no_form_selected': 'No form selected',
      'no_form_selected_hint': 'Open the menu and create or select a form',
      'open_forms': 'Open Forms',

      // Shared
      'cancel': 'Cancel',
      'delete': 'Delete',
      'save': 'Save',
      'add': 'Add',
      'rename': 'Rename',

      // Forms drawer
      'drawer_title': 'My Forms',
      'drawer_form_count_one': '1 form',
      'drawer_form_count_many': '%s forms',
      'drawer_question_count_one': '1 question',
      'drawer_question_count_many': '%s questions',
      'no_forms': 'No forms yet.\nTap + to create one.',
      'new_form': 'New Form',
      'new_form_dialog_title': 'New Form',
      'rename_form_dialog_title': 'Rename Form',
      'delete_form_dialog_title': 'Delete form?',
      'delete_form_content': '"%s" and all its questions will be permanently removed.',
      'form_title_label': 'Form title',
      'form_title_hint': 'e.g. Customer Survey',
      'language_section': 'Language',

      // Editor view
      'add_question': 'Add Question',
      'no_questions': 'No questions yet',
      'no_questions_hint': 'Tap "Add Question" to get started',
      'edit_question_tooltip': 'Edit question',
      'delete_question_tooltip': 'Delete question',
      'delete_question_title': 'Delete question?',
      'delete_question_content': '"%s" will be permanently removed.',

      // Answer view
      'no_questions_to_export': 'No questions to export',
      'export_success': 'Exported! Check your downloads.',
      'export_failure': 'Export failed — see console.',
      'text_answer_hint': 'Your answer…',
      'number_answer_hint': '0',
      'yes': 'Yes',
      'no': 'No',
      'no_options': 'No options defined for this question.',
      'no_questions_answer': 'No questions to answer',
      'no_questions_answer_hint': 'Go to the Questions tab to create some first',
      'export_excel': 'Export to Excel',
      'clear_form': 'Clear Form',

      // Question form dialog
      'edit_question_dialog_title': 'Edit Question',
      'new_question_dialog_title': 'New Question',
      'question_title_label': 'Question title',
      'question_type_label': 'Question type',
      'options_section': 'Options',
      'option_label': 'Option %s',
      'remove_option': 'Remove option',
      'add_option': 'Add option',
      'min_options_error': 'Add at least 2 non-empty options',

      // Question types
      'question_type_text': 'Text',
      'question_type_number': 'Number',
      'question_type_yes_no': 'Yes / No',
      'question_type_multiple_choice': 'Multiple Choice',

      // Excel export headers
      'excel_sheet_name': 'Answers',
      'excel_header_question': 'Question',
      'excel_header_type': 'Type',
      'excel_header_answer': 'Answer',
      'excel_yes': 'Yes',
      'excel_no': 'No',

      // AppBar
      "github_repo": "GitHub Repository",
      "about": "About",
      "developed_by": "Developed by @LuisReyes98",
    },
    'es': {
      // App shell
      'app_title': 'Formulario a Excel',
      'tab_questions': 'Preguntas',
      'tab_answer': 'Responder',
      'no_form_selected': 'Sin formulario seleccionado',
      'no_form_selected_hint': 'Abre el menú y crea o selecciona un formulario',
      'open_forms': 'Abrir Formularios',

      // Shared
      'cancel': 'Cancelar',
      'delete': 'Eliminar',
      'save': 'Guardar',
      'add': 'Agregar',
      'rename': 'Renombrar',

      // Forms drawer
      'drawer_title': 'Mis Formularios',
      'drawer_form_count_one': '1 formulario',
      'drawer_form_count_many': '%s formularios',
      'drawer_question_count_one': '1 pregunta',
      'drawer_question_count_many': '%s preguntas',
      'no_forms': 'Sin formularios.\nToca + para crear uno.',
      'new_form': 'Nuevo Formulario',
      'new_form_dialog_title': 'Nuevo Formulario',
      'rename_form_dialog_title': 'Renombrar Formulario',
      'delete_form_dialog_title': '¿Eliminar formulario?',
      'delete_form_content': '"%s" y todas sus preguntas serán eliminadas permanentemente.',
      'form_title_label': 'Título del formulario',
      'form_title_hint': 'ej. Encuesta de Clientes',
      'language_section': 'Idioma',

      // Editor view
      'add_question': 'Agregar Pregunta',
      'no_questions': 'Sin preguntas aún',
      'no_questions_hint': 'Toca "Agregar Pregunta" para comenzar',
      'edit_question_tooltip': 'Editar pregunta',
      'delete_question_tooltip': 'Eliminar pregunta',
      'delete_question_title': '¿Eliminar pregunta?',
      'delete_question_content': '"%s" será eliminada permanentemente.',

      // Answer view
      'no_questions_to_export': 'No hay preguntas para exportar',
      'export_success': '¡Exportado! Revisa tus descargas.',
      'export_failure': 'Error al exportar — revisa la consola.',
      'text_answer_hint': 'Tu respuesta…',
      'number_answer_hint': '0',
      'yes': 'Sí',
      'no': 'No',
      'no_options': 'Sin opciones definidas para esta pregunta.',
      'no_questions_answer': 'Sin preguntas para responder',
      'no_questions_answer_hint': 'Ve a la pestaña de Preguntas para crear algunas primero',
      'export_excel': 'Exportar a Excel',
      'clear_form': 'Limpiar Formulario',

      // Question form dialog
      'edit_question_dialog_title': 'Editar Pregunta',
      'new_question_dialog_title': 'Nueva Pregunta',
      'question_title_label': 'Título de la pregunta',
      'question_type_label': 'Tipo de pregunta',
      'options_section': 'Opciones',
      'option_label': 'Opción %s',
      'remove_option': 'Eliminar opción',
      'add_option': 'Agregar opción',
      'min_options_error': 'Agrega al menos 2 opciones no vacías',

      // Question types
      'question_type_text': 'Texto',
      'question_type_number': 'Número',
      'question_type_yes_no': 'Sí / No',
      'question_type_multiple_choice': 'Opción Múltiple',

      // Excel export headers
      'excel_sheet_name': 'Respuestas',
      'excel_header_question': 'Pregunta',
      'excel_header_type': 'Tipo',
      'excel_header_answer': 'Respuesta',
      'excel_yes': 'Sí',
      'excel_no': 'No',

      // AppBar
      "github_repo": "Repositorio GitHub",
      "about": "Acerca de",
      "developed_by": "Desarrollado por @LuisReyes98",
    },
  };
}
