import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/features/dynamic_quiz/catalog/schema.dart';
import 'package:snap_cards/features/dynamic_quiz/quiz_registry.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/shared/decoration.dart';

CatalogItem quizCardCatalogItem(DynamicQuizRegistry registry) =>
    CatalogItem(
      name: 'QuizCard',
      dataSchema: quizCardSchema,
      widgetBuilder: (itemContext) {
        final data = itemContext.data as JsonMap;
        final question = data['question'] as String? ?? '';
        final questionIndex =
            (data['questionIndex'] as num?)?.toInt() ?? 0;
        final totalQuestions =
            (data['totalQuestions'] as num?)?.toInt() ?? 1;
        final childIds =
            (data['answers'] as List?)?.cast<String>() ?? const [];

        return _QuizCardLayout(
          question: question,
          questionIndex: questionIndex,
          totalQuestions: totalQuestions,
          answers: _answers(
            childComponentIds: childIds,
            itemContext: itemContext,
            registry: registry,
            questionIndex: questionIndex,
            question: question,
          ),
        );
      },
      exampleData: [
        () => '''
      [
        {
          "id": "root",
          "component": "QuizCard",
          "question": "Which function creates a new signal?",
          "questionIndex": 0,
          "totalQuestions": 3,
          "answers": ["a1", "a2", "a3"]
        },
        {
          "id": "a1",
          "component": "QuizAnswer",
          "answer": "signal",
          "index": 0,
          "isCorrect": true
        },
        {
          "id": "a2",
          "component": "QuizAnswer",
          "answer": "computed",
          "index": 1,
          "isCorrect": false
        },
        {
          "id": "a3",
          "component": "QuizAnswer",
          "answer": "untracked",
          "index": 2,
          "isCorrect": false
        }
      ]
    ''',
      ],
    );

Widget _answers({
  required List<String> childComponentIds,
  required CatalogItemContext itemContext,
  required DynamicQuizRegistry registry,
  required int questionIndex,
  required String question,
}) {
  _register(
    registry: registry,
    questionIndex: questionIndex,
    question: question,
    childComponentIds: childComponentIds,
    getComponent: itemContext.getComponent,
  );
  return Column(
    spacing: 10,
    children: [
      for (final id in childComponentIds) itemContext.buildChild(id),
    ],
  );
}

class _QuizCardLayout extends StatelessWidget {
  const _QuizCardLayout({
    required this.question,
    required this.questionIndex,
    required this.totalQuestions,
    required this.answers,
  });

  final String question;
  final int questionIndex;
  final int totalQuestions;
  final Widget answers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
            horizontal: 20,
          ).copyWith(
            bottom: 10,
          ),
      child: Column(
        mainAxisAlignment: .center,
        spacing: 5,
        children: [
          Container(
            decoration: decoration(Colors.teal),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  '${questionIndex + 1}/$totalQuestions',
                  style: GoogleFonts.fredoka(
                    fontSize: 25,
                    fontWeight: FontWeight.w500,
                    color: Colors.green,
                  ),
                ),
                Text(
                  question,
                  textAlign: .center,
                  style: GoogleFonts.fredoka(
                    fontSize: 25,
                    fontWeight: FontWeight.w500,
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
          ),
          answers,
        ],
      ),
    );
  }
}

void _register({
  required DynamicQuizRegistry registry,
  required int questionIndex,
  required String question,
  required List<String> childComponentIds,
  required GetComponentCallback getComponent,
}) {
  final answers = <String>[];
  final resolved = <String>[];
  var correctAnswerIndex = 0;

  for (final id in childComponentIds) {
    final properties = getComponent(id)?.properties;
    if (properties == null) {
      continue;
    }
    if (properties['isCorrect'] == true) {
      correctAnswerIndex = answers.length;
    }
    answers.add(properties['answer'] as String? ?? '');
    resolved.add(id);
  }

  if (answers.isEmpty) {
    return;
  }

  registry.registerQuestion(
    questionIndex: questionIndex,
    answerComponentIds: resolved,
    question: QuizQuestion(
      question: question,
      answers: answers,
      correctAnswerIndex: correctAnswerIndex,
    ),
  );
}
