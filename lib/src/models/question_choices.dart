import 'package:flutter/foundation.dart';

/// A model class representing a single question with its unique identifier and multiple-choice options.
/// This class handles the data structure and provides methods for JSON serialization/deserialization.
class QuestionChoices {
  /// A unique identifier for the question. Useful for database operations or tracking.
  final String id;

  /// The text content of the question.
  final String question;

  /// A list of strings representing the multiple-choice options for the question.
  final List<String> choices;

  /// Creates a [QuestionChoices] instance.
  ///
  /// All parameters are required and immutable. The `const` constructor
  /// allows for compile-time constants, which can improve performance
  /// when creating fixed lists of questions.
  const QuestionChoices({
    required this.id,
    required this.question,
    required this.choices,
  });

  /// Returns a copy of this [QuestionChoices] with the given fields replaced.
  QuestionChoices copyWith({
    String? id,
    String? question,
    List<String>? choices,
  }) {
    return QuestionChoices(
      id: id ?? this.id,
      question: question ?? this.question,
      choices: choices ?? this.choices,
    );
  }

  /// Converts a [QuestionChoices] object into a [Map<String, dynamic>]
  /// that is compatible with JSON serialization.
  ///
  /// Returns a map containing the question's ID, question text, and choices.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'choices': choices,
    };
  }

  /// Creates a [QuestionChoices] object from a [Map<String, dynamic>].
  ///
  /// Throws a [FormatException] if required keys (`id`, `question`, `choices`)
  /// are missing or have unexpected types.
  factory QuestionChoices.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final question = json['question'];
    final rawChoices = json['choices'];

    if (id is! String || question is! String || rawChoices is! List) {
      throw const FormatException(
        'Invalid QuestionChoices JSON: expected String "id", String "question", and List<String> "choices".',
      );
    }

    if (rawChoices.any((item) => item is! String)) {
      throw const FormatException(
        'Invalid QuestionChoices JSON: all elements in "choices" must be Strings.',
      );
    }

    return QuestionChoices(
      id: id,
      question: question,
      choices: List<String>.from(rawChoices),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuestionChoices &&
        other.id == id &&
        other.question == question &&
        listEquals(other.choices, choices);
  }

  @override
  int get hashCode => Object.hash(id, question, Object.hashAll(choices));
}
