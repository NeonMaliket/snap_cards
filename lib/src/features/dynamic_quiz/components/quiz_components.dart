import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Introspected()
@JsonClassDescription('A quiz about the document: a title and 3 cards')
class QuizComponent {
  const QuizComponent({required this.title, required this.cards});

  @JsonPropertyDescription('A short title for the whole quiz')
  @NotBlank()
  final String title;

  @JsonPropertyDescription('Exactly 3 cards, one question each')
  @Length(min: 3, max: 3)
  final List<QuizCardComponent> cards;
}

@Introspected()
@JsonClassDescription('One question with the answers to pick from')
class QuizCardComponent {
  const QuizCardComponent({required this.question, required this.answers});

  @JsonPropertyDescription('The question, as a teacher asks it')
  @NotBlank()
  final String question;

  @JsonPropertyDescription(
    'Exactly 3 short, different answers; exactly one has isCorrect true',
  )
  @Length(min: 3, max: 3)
  @DistinctAnswers()
  final List<QuizAnswerComponent> answers;
}

@Introspected()
@JsonClassDescription('One answer the student can pick')
class QuizAnswerComponent {
  const QuizAnswerComponent({
    required this.answer,
    required this.isCorrect,
    this.onPick = const PickAnswer(),
  });

  @JsonPropertyDescription('The answer text, short')
  @NotBlank()
  final String answer;

  @JsonPropertyDescription('Whether this is the correct answer of its card')
  final bool isCorrect;

  @A2uiAction()
  @JsonPropertyDescription('Always Event("PickAnswer")')
  final PickAnswer onPick;
}

@Introspected()
class PickAnswer {
  const PickAnswer();
}

class DistinctAnswers extends Constraint {
  const DistinctAnswers({super.message});

  @override
  String get name => 'DistinctAnswers';

  @override
  String get defaultMessage => 'the answers of a card must all differ';

  @override
  bool isValid(Object? value) =>
      value is! List<QuizAnswerComponent> ||
      value.map((a) => a.answer.trim().toLowerCase()).toSet().length ==
          value.length;
}
