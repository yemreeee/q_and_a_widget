import 'package:flutter/foundation.dart';
import 'package:q_and_a_widget/src/models/question_choices.dart';

/// [QuestionViewModel] manages the application's logic and data related to questions.
/// It acts as an intermediary between the UI (View) and the data (Model),
/// extending [ChangeNotifier] so widgets can reactively listen to state changes.
class QuestionViewModel extends ChangeNotifier {
  /// A default, immutable list of dummy questions.
  /// Used if no custom questions are provided during ViewModel initialization.
  final List<QuestionChoices> _dummyQuestions = const [
    QuestionChoices(
      id: 'q1',
      question: 'What is the capital of Turkey?',
      choices: ['Istanbul', 'İzmir', 'Ankara', 'Bursa'],
    ),
    QuestionChoices(
      id: 'q2',
      question: 'What is the highest mountain in the world?',
      choices: ['K2', 'Mount Everest', 'Kangchenjunga', 'Lhotse'],
    ),
    QuestionChoices(
      id: 'q3',
      question: 'Which planet is known as the Red Planet?',
      choices: ['Earth', 'Mars', 'Jupiter', 'Venus'],
    ),
    QuestionChoices(
      id: 'q4',
      question: 'What is the largest ocean on Earth?',
      choices: [
        'Atlantic Ocean',
        'Indian Ocean',
        'Arctic Ocean',
        'Pacific Ocean',
      ],
    ),
  ];

  /// The actual list of questions that this ViewModel will provide to the UI.
  late final List<QuestionChoices> _questions;

  /// Stores the currently selected answer for each question ID.
  final Map<String, String> _allSelectedAnswers = {};

  /// Fallback map for question texts when a question ID is not in [_questions].
  final Map<String, String> _fallbackQuestionTexts = {};

  /// Constructs a [QuestionViewModel].
  ///
  /// If a [questions] list is provided, it will be used. Otherwise,
  /// the [_dummyQuestions] list will be used as the default.
  QuestionViewModel({List<QuestionChoices>? questions}) {
    _questions = questions ?? _dummyQuestions;
  }

  /// Provides the list of questions managed by this ViewModel.
  List<QuestionChoices> get questions => _questions;

  /// An unmodifiable map of question IDs to their currently selected answers.
  Map<String, String> get selectedAnswers =>
      Map.unmodifiable(_allSelectedAnswers);

  /// The number of questions that currently have a selected answer.
  int get answeredCount => _allSelectedAnswers.length;

  /// Whether every question in [questions] has a selected answer.
  bool get isAllAnswered =>
      _questions.every((q) => _allSelectedAnswers.containsKey(q.id));

  /// Returns the selected answer for [questionId], or `null` if not answered yet.
  String? getSelectedAnswer(String questionId) =>
      _allSelectedAnswers[questionId];

  /// Handles the selection of a choice for a specific question.
  ///
  /// Updates the internal state of selected answers, notifies listeners,
  /// and returns a [List<Map<String, String>>] representing all currently
  /// selected answers.
  List<Map<String, String>> handleChoiceSelected(
    String questionId,
    String questionText,
    String selectedChoice,
  ) {
    _allSelectedAnswers[questionId] = selectedChoice;
    _fallbackQuestionTexts[questionId] = questionText;

    final jsonOutputList = _allSelectedAnswers.entries.map((entry) {
      final matchedQuestion =
          _questions.where((q) => q.id == entry.key).firstOrNull;
      return {
        'question_id': entry.key,
        'question_text': matchedQuestion?.question ??
            _fallbackQuestionTexts[entry.key] ??
            '',
        'selected_answer': entry.value,
      };
    }).toList();

    notifyListeners();
    return jsonOutputList;
  }

  /// Clears all selected answers and notifies listeners.
  void clearAnswers() {
    if (_allSelectedAnswers.isEmpty) return;
    _allSelectedAnswers.clear();
    _fallbackQuestionTexts.clear();
    notifyListeners();
  }
}
