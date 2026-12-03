## 0.0.1

* Initial release.

## 0.0.2

* Minor changes have been made.

## 0.0.3

* Updated library version.

## 0.0.4

* Refactor: Use named parameters for QuestionChoices constructor

## 0.0.5

* Refactored the usage of RadioListTile by wrapping it with the RadioGroup widget to address deprecation of properties such as onChanged and groupValue, ensuring compatibility with the latest Flutter guidelines.

## 0.1.0

* Replaced deprecated `package:flutter/material.dart` imports with `package:material_ui/material_ui.dart`.
* Added library-level documentation comment to `q_and_a_widget.dart`.
* Fixed `QuestionWidget` to wrap all choices in a single `RadioGroup<String>`.
* Added `selectedChoice`, `initialSelectedChoice`, `didUpdateWidget` synchronization, theme-aware defaults, and optional styling parameters (`margin`, `padding`, `elevation`, `shape`, `questionStyle`, `choiceStyle`, `activeColor`, `controlAffinity`) to `QuestionWidget`.
* Made `QuestionViewModel` extend `ChangeNotifier` and added `selectedAnswers`, `getSelectedAnswer`, `answeredCount`, `isAllAnswered`, and `clearAnswers`. Fixed `handleChoiceSelected` fallback when a question ID is not in `questions`.
* Added `copyWith`, `==`, `hashCode`, and `FormatException` validation in `fromJson` to `QuestionChoices`.