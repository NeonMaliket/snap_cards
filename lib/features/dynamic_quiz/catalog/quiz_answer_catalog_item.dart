import 'package:genui/genui.dart';
import 'package:signals/signals_flutter.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/schema.dart';
import 'package:snap_cards/features/dynamic_quiz/quiz_registry.dart';
import 'package:snap_cards/features/quiz/components/quiz_answer.dart';

CatalogItem quizAnswerCatalogItem(DynamicQuizRegistry registry) => CatalogItem(
  name: 'QuizAnswer',
  dataSchema: quizAnswerSchema,
  widgetBuilder: (itemContext) {
    final data = itemContext.data as JsonMap;
    final answer = data['answer'] as String? ?? '';
    final index = (data['index'] as num?)?.toInt() ?? 0;
    final isCorrect = data['isCorrect'] as bool? ?? false;
    
    final questionIndex = registry.answerOwner[itemContext.id];

    return SignalBuilder(
      builder: (_) {
        final selected =
            questionIndex != null &&
            registry.selection[questionIndex] == answer;
        return QuizAnswer(
          answer: answer,
          index: index,
          isCorrect: isCorrect,
          showResult: false,
          selected: selected,
          onAnswer: () {
            if (questionIndex == null) {
              return;
            }
            registry.selection[questionIndex] = answer;
          },
        );
      },
    );
  },
  exampleData: [
    () => '''
      [
        {
          "id": "root",
          "component": "QuizAnswer",
          "answer": "The signal function",
          "index": 0,
          "isCorrect": true
        }
      ]
    ''',
  ],
);
