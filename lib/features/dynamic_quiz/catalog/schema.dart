import 'package:json_schema_builder/json_schema_builder.dart';

final quizTitleSchema = S.object(
  description: 'The heading of a quiz, showing its title.',
  properties: {
    'title': S.string(
      description: 'The title of the quiz.',
    ),
  },
  required: ['title'],
);

final quizAnswerSchema = S.object(
  description:
      'A single tappable answer option belonging to a QuizCard. Tapping it '
      'selects it as the user answer for that question.',
  properties: {
    'answer': S.string(
      description: 'The answer text shown to the user.',
    ),
    'index': S.integer(
      description:
          'Zero-based position of this answer within its card. Rendered to '
          'the user as index + 1.',
      minimum: 0,
    ),
    'isCorrect': S.boolean(
      description: 'Whether this answer is the correct one.',
    ),
  },
  required: ['answer', 'index', 'isCorrect'],
);

final quizCardSchema = S.object(
  description:
      'A single quiz question with its answer options and a progress '
      'counter.',
  properties: {
    'question': S.string(
      description: 'The question text.',
    ),
    'questionIndex': S.integer(
      description:
          'Zero-based index of this question in the quiz. Rendered to the '
          'user as questionIndex + 1.',
      minimum: 0,
    ),
    'totalQuestions': S.integer(
      description: 'Total number of questions in the quiz.',
      minimum: 1,
    ),
    'answers': S.list(
      description:
          'The IDs of the QuizAnswer components offered for this question. '
          'Exactly one of them must have isCorrect set to true.',
      items: S.string(description: 'Component ID'),
    ),
  },
  required: [
    'question',
    'questionIndex',
    'totalQuestions',
    'answers',
  ],
);
