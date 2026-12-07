import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/dynamic_quiz/components/quiz_components.dart';
import 'package:snap_cards/src/features/dynamic_quiz/quiz_selections.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_surface.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';
import 'package:spring_boot_starter_test/spring_boot_starter_test.dart';

final quiz = QuizComponent(
  title: 'Capitals',
  cards: [
    for (final (country, capital) in [
      ('France', 'Paris'),
      ('Spain', 'Madrid'),
      ('Italy', 'Rome'),
    ])
      QuizCardComponent(
        question: 'What is the capital of $country?',
        answers: [
          QuizAnswerComponent(answer: capital, isCorrect: true),
          QuizAnswerComponent(answer: 'Berlin', isCorrect: false),
          QuizAnswerComponent(answer: 'Vienna', isCorrect: false),
        ],
      ),
  ],
);

void main() {
  final app = springBootTest(springApplication, profiles: ['test']);

  testWidgets('the quiz renders through the catalog', (_) async {
    final (processor, surface) = app.getBean<QuizSurface>().render(quiz);
    addTearDown(processor.dispose);

    expect(app.getBean<A2uiCatalog>().validate(surface), isEmpty);
    expect(surface.componentsModel.get('root')?.type, 'Quiz');
  });

  testWidgets('a card with the same answer twice goes back to the model', (
    _,
  ) async {
    final repeated = QuizComponent(
      title: 'Capitals',
      cards: [
        for (final card in quiz.cards)
          QuizCardComponent(
            question: card.question,
            answers: [
              card.answers[0],
              card.answers[1],
              QuizAnswerComponent(answer: 'berlin ', isCorrect: false),
            ],
          ),
      ],
    );
    final (processor, surface) = app.getBean<QuizSurface>().render(repeated);
    addTearDown(processor.dispose);

    final errors = app.getBean<A2uiCatalog>().validate(surface);
    expect(errors, isNotEmpty);
    expect(errors.first.message, contains('must all differ'));
  });

  testWidgets('a tap on an answer picks it', (tester) async {
    final selections = app.getBean<QuizSelections>()..clear();
    final (processor, surface) = app.getBean<QuizSurface>().render(quiz);
    addTearDown(processor.dispose);

    await tester.pumpWidget(
      SpringScope(
        applicationContext: app.context,
        child: SpringApp(
          home: SingleChildScrollView(child: A2uiSurface(surface: surface)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Paris'));
    await tester.pump();

    expect(selections.quiz?.title, 'Capitals');
    expect(find.text('2/3'), findsOneWidget);
    for (final number in ['1. ', '2. ', '3. ']) {
      expect(find.textContaining(number), findsNWidgets(3));
    }
    expect(selections.isPicked(quiz.cards.first, 'Paris'), isTrue);
    expect(selections.isComplete, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('the correct answer lands on different places', () {
    final selections = app.getBean<QuizSelections>()..clear();
    final places = {
      for (var i = 0; i < 30; i++)
        selections
            .orderOf(
              QuizCardComponent(
                question: 'Question $i?',
                answers: quiz.cards.first.answers,
              ),
            )
            .indexOf(0),
    };
    expect(places, {0, 1, 2});
  });
}
