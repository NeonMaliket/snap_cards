import 'dart:convert';

import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/dynamic_quiz/components/quiz_components.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

typedef QuizRender = (
  MessageProcessor<ComponentImplementation> processor,
  SurfaceModel<ComponentImplementation> surface,
);

@Service()
@Log()
class QuizSurface {
  QuizSurface(this._catalog);

  final A2uiCatalog _catalog;

  QuizRender render(QuizComponent quiz) {
    final processor = _catalog.processor(
      outbound: (message) => log.warning(jsonEncode(message.toJson())),
    );
    SurfaceModel<ComponentImplementation>? surface;
    processor.model.onSurfaceCreated.subscribe((created) => surface = created);
    processor.processMessages([
      {
        'version': '1.0',
        'createSurface': {
          'surfaceId': 'quiz',
          'catalogId': _catalog.id,
          'components': _components(quiz),
        },
      },
    ]);
    return (processor, surface!);
  }

  List<Map<String, Object?>> _components(QuizComponent quiz) => [
    {
      'id': 'root',
      'component': 'Quiz',
      'title': quiz.title,
      'cards': [for (var c = 0; c < quiz.cards.length; c++) 'q$c'],
    },
    for (final (c, card) in quiz.cards.indexed) ...[
      {
        'id': 'q$c',
        'component': 'QuizCard',
        'question': card.question,
        'answers': [for (var a = 0; a < card.answers.length; a++) 'q${c}a$a'],
      },
      for (final (a, answer) in card.answers.indexed)
        {
          'id': 'q${c}a$a',
          'component': 'QuizAnswer',
          'answer': answer.answer,
          'isCorrect': answer.isCorrect,
          'onPick': const {
            'event': {'name': 'PickAnswer', 'context': <String, Object?>{}},
          },
        },
    ],
  ];
}
