import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:q_and_a_widget/q_and_a_widget.dart';

void main() {
  group('QuestionChoices', () {
    test('QuestionChoices can be instantiated with valid data', () {
      const question = 'Test Question';
      const choices = ['Option A', 'Option B'];
      const id = 'q_test_1';

      const qc = QuestionChoices(id: id, question: question, choices: choices);

      expect(qc.id, id);
      expect(qc.question, question);
      expect(qc.choices, choices);
    });

    test('QuestionChoices can be converted to JSON map', () {
      const question = 'Test Question';
      const choices = ['Option A', 'Option B'];
      const id = 'q_test_2';

      const qc = QuestionChoices(id: id, question: question, choices: choices);
      final jsonMap = qc.toJson();

      expect(jsonMap['id'], id);
      expect(jsonMap['question'], question);
      expect(jsonMap['choices'], choices);
      expect(jsonMap.length, 3);
    });

    test('QuestionChoices can be created from JSON map', () {
      final jsonMap = {
        'id': 'q_test_3',
        'question': 'Another Test Question',
        'choices': ['Opt 1', 'Opt 2', 'Opt 3'],
      };

      final qc = QuestionChoices.fromJson(jsonMap);

      expect(qc.id, 'q_test_3');
      expect(qc.question, 'Another Test Question');
      expect(qc.choices, ['Opt 1', 'Opt 2', 'Opt 3']);
    });

    test('QuestionChoices supports equality, hashCode, and copyWith', () {
      const qc1 = QuestionChoices(
        id: 'q1',
        question: 'Question 1',
        choices: ['A', 'B'],
      );
      const qc2 = QuestionChoices(
        id: 'q1',
        question: 'Question 1',
        choices: ['A', 'B'],
      );
      final qc3 = qc1.copyWith(question: 'Updated Question');

      expect(qc1, equals(qc2));
      expect(qc1.hashCode, equals(qc2.hashCode));
      expect(qc3.id, 'q1');
      expect(qc3.question, 'Updated Question');
      expect(qc3.choices, ['A', 'B']);
      expect(qc1, isNot(equals(qc3)));
    });

    test('QuestionChoices.fromJson throws FormatException on invalid JSON', () {
      expect(
        () => QuestionChoices.fromJson({'id': 'q1', 'question': 'Q'}),
        throwsFormatException,
      );
      expect(
        () => QuestionChoices.fromJson({
          'id': 'q1',
          'question': 'Q',
          'choices': ['A', 123],
        }),
        throwsFormatException,
      );
    });
  });

  group('QuestionViewModel', () {
    test('ViewModel loads dummy questions when no questions are provided', () {
      final viewModel = QuestionViewModel();
      expect(viewModel.questions.isNotEmpty, true);
      expect(viewModel.questions.length, 4);
      expect(viewModel.questions[0].id, 'q1');
    });

    test('ViewModel loads custom questions when provided', () {
      const customQuestions = [
        QuestionChoices(
          id: 'custom1',
          question: 'Custom Q1',
          choices: ['C1 A', 'C1 B'],
        ),
        QuestionChoices(
          id: 'custom2',
          question: 'Custom Q2',
          choices: ['C2 A', 'C2 B'],
        ),
      ];
      final viewModel = QuestionViewModel(questions: customQuestions);
      expect(viewModel.questions, customQuestions);
      expect(viewModel.questions.length, 2);
      expect(viewModel.questions[0].id, 'custom1');
    });

    test('handleChoiceSelected updates state and returns correct JSON list',
        () {
      final viewModel = QuestionViewModel();

      final result1 = viewModel.handleChoiceSelected(
        'q1',
        'What is the capital of Turkey?',
        'Ankara',
      );
      expect(result1.length, 1);
      expect(result1[0]['question_id'], 'q1');
      expect(result1[0]['selected_answer'], 'Ankara');
      expect(result1[0]['question_text'], 'What is the capital of Turkey?');

      final result2 = viewModel.handleChoiceSelected(
        'q2',
        'What is the highest mountain in the world?',
        'Mount Everest',
      );
      expect(result2.length, 2);
      expect(result2[0]['question_id'], 'q1');
      expect(result2[0]['selected_answer'], 'Ankara');
      expect(result2[1]['question_id'], 'q2');
      expect(result2[1]['selected_answer'], 'Mount Everest');
      expect(
        result2[1]['question_text'],
        'What is the highest mountain in the world?',
      );

      final result3 = viewModel.handleChoiceSelected(
        'q1',
        'What is the capital of Turkey?',
        'Istanbul',
      );
      expect(result3.length, 2);
      expect(result3[0]['question_id'], 'q1');
      expect(result3[0]['selected_answer'], 'Istanbul');
      expect(result3[1]['question_id'], 'q2');
      expect(result3[1]['selected_answer'], 'Mount Everest');
    });

    test(
        'ViewModel notifies listeners, tracks progress, clears answers, and handles unknown IDs',
        () {
      const customQuestions = [
        QuestionChoices(id: 'q1', question: 'Q1', choices: ['A', 'B']),
        QuestionChoices(id: 'q2', question: 'Q2', choices: ['C', 'D']),
      ];
      final viewModel = QuestionViewModel(questions: customQuestions);
      var notifyCount = 0;
      viewModel.addListener(() => notifyCount++);

      expect(viewModel.answeredCount, 0);
      expect(viewModel.isAllAnswered, isFalse);
      expect(viewModel.getSelectedAnswer('q1'), isNull);

      viewModel.handleChoiceSelected('q1', 'Q1', 'A');
      expect(notifyCount, 1);
      expect(viewModel.answeredCount, 1);
      expect(viewModel.isAllAnswered, isFalse);
      expect(viewModel.getSelectedAnswer('q1'), 'A');
      expect(viewModel.selectedAnswers, {'q1': 'A'});

      viewModel.handleChoiceSelected('q2', 'Q2', 'D');
      expect(notifyCount, 2);
      expect(viewModel.answeredCount, 2);
      expect(viewModel.isAllAnswered, isTrue);

      // Unknown question ID should fall back to provided questionText without throwing.
      final unknownResult =
          viewModel.handleChoiceSelected('extra', 'Extra Question', 'Yes');
      expect(unknownResult.last['question_text'], 'Extra Question');
      expect(notifyCount, 3);

      viewModel.clearAnswers();
      expect(notifyCount, 4);
      expect(viewModel.answeredCount, 0);
      expect(viewModel.selectedAnswers, isEmpty);
    });
  });

  group('QuestionWidget', () {
    testWidgets('renders question and choices inside a single RadioGroup',
        (WidgetTester tester) async {
      const question = QuestionChoices(
        id: 'q1',
        question: 'Select one:',
        choices: ['Alpha', 'Beta', 'Gamma'],
      );
      String? callbackId;
      String? callbackText;
      String? callbackChoice;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuestionWidget(
              questionData: question,
              onChoiceSelected: (id, text, choice) {
                callbackId = id;
                callbackText = text;
                callbackChoice = choice;
              },
            ),
          ),
        ),
      );

      expect(find.text('Select one:'), findsOneWidget);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
      expect(find.text('Gamma'), findsOneWidget);
      expect(find.byType(RadioGroup<String>), findsOneWidget);

      await tester.tap(find.text('Beta'));
      await tester.pump();

      expect(callbackId, 'q1');
      expect(callbackText, 'Select one:');
      expect(callbackChoice, 'Beta');
    });

    testWidgets('respects initialSelectedChoice and resets on question change',
        (WidgetTester tester) async {
      const q1 = QuestionChoices(
        id: 'q1',
        question: 'First question',
        choices: ['A', 'B'],
      );
      const q2 = QuestionChoices(
        id: 'q2',
        question: 'Second question',
        choices: ['A', 'B'],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: QuestionWidget(
              questionData: q1,
              initialSelectedChoice: 'A',
            ),
          ),
        ),
      );

      RadioGroup<String> group = tester.widget(find.byType(RadioGroup<String>));
      expect(group.groupValue, 'A');

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: QuestionWidget(
              questionData: q2,
            ),
          ),
        ),
      );

      group = tester.widget(find.byType(RadioGroup<String>));
      expect(group.groupValue, isNull);
    });
  });
}
