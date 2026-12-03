import 'package:material_ui/material_ui.dart';
import 'package:q_and_a_widget/src/models/question_choices.dart';

/// A Flutter widget that displays a single question with its multiple-choice
/// options as radio buttons. It's a reusable UI component.
class QuestionWidget extends StatefulWidget {
  /// The data model containing the question text, ID, and choices.
  final QuestionChoices questionData;

  /// A callback function that is invoked when a user selects a radio button.
  /// It provides the question's ID, its text, and the selected choice.
  final void Function(
    String questionId,
    String questionText,
    String selectedChoice,
  )? onChoiceSelected;

  /// Optional controlled selected choice.
  ///
  /// When non-null, the widget displays this value as the selected option.
  /// Combine with [onChoiceSelected] to manage selection state externally.
  final String? selectedChoice;

  /// Optional initial selected choice for uncontrolled usage.
  final String? initialSelectedChoice;

  /// Outer margin around the question [Card].
  final EdgeInsetsGeometry? margin;

  /// Inner padding inside the question [Card].
  final EdgeInsetsGeometry? padding;

  /// Elevation of the question [Card].
  final double? elevation;

  /// Shape of the question [Card].
  final ShapeBorder? shape;

  /// Text style for the question title.
  final TextStyle? questionStyle;

  /// Text style for each choice label.
  final TextStyle? choiceStyle;

  /// Active color for the selected radio button.
  final Color? activeColor;

  /// Placement of the radio button relative to the choice label.
  final ListTileControlAffinity controlAffinity;

  /// Creates a [QuestionWidget].
  const QuestionWidget({
    super.key,
    required this.questionData,
    this.onChoiceSelected,
    this.selectedChoice,
    this.initialSelectedChoice,
    this.margin,
    this.padding,
    this.elevation,
    this.shape,
    this.questionStyle,
    this.choiceStyle,
    this.activeColor,
    this.controlAffinity = ListTileControlAffinity.leading,
  });

  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

/// The mutable state for the [QuestionWidget].
class _QuestionWidgetState extends State<QuestionWidget> {
  String? _selectedChoice;

  String? get _effectiveSelectedChoice =>
      widget.selectedChoice ?? _selectedChoice;

  @override
  void initState() {
    super.initState();
    _selectedChoice = widget.selectedChoice ?? widget.initialSelectedChoice;
  }

  @override
  void didUpdateWidget(covariant QuestionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedChoice != oldWidget.selectedChoice) {
      _selectedChoice = widget.selectedChoice;
    } else if (widget.questionData.id != oldWidget.questionData.id) {
      _selectedChoice = widget.initialSelectedChoice;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveQuestionStyle = widget.questionStyle ??
        theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ) ??
        TextStyle(
          fontSize: 20.0,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        );
    final effectiveChoiceStyle =
        widget.choiceStyle ?? theme.textTheme.bodyLarge;
    final effectiveActiveColor =
        widget.activeColor ?? theme.colorScheme.primary;

    return Card(
      margin: widget.margin ?? const EdgeInsets.all(16.0),
      elevation: widget.elevation ?? 8.0,
      shape: widget.shape ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
      child: Padding(
        padding: widget.padding ?? const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.questionData.question,
              style: effectiveQuestionStyle,
            ),
            const SizedBox(height: 15.0),
            RadioGroup<String>(
              groupValue: _effectiveSelectedChoice,
              onChanged: (String? value) {
                if (value == null) return;
                if (widget.selectedChoice == null) {
                  setState(() {
                    _selectedChoice = value;
                  });
                }
                widget.onChoiceSelected?.call(
                  widget.questionData.id,
                  widget.questionData.question,
                  value,
                );
              },
              child: Column(
                children: widget.questionData.choices.map((choice) {
                  return RadioListTile<String>(
                    title: Text(
                      choice,
                      style: effectiveChoiceStyle,
                    ),
                    value: choice,
                    activeColor: effectiveActiveColor,
                    controlAffinity: widget.controlAffinity,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
