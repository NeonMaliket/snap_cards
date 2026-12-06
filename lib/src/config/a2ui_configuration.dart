import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/features/dynamic_quiz/components/quiz_components.dart';
import 'package:snap_cards/src/features/dynamic_quiz/quiz_selections.dart';
import 'package:snap_cards/src/shared/snap_box.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart'
    show A2uiActionHandler, A2uiComponent, Bean, Configuration;
import 'package:spring_boot_starter_flutter_signals/spring_boot_starter_flutter_signals.dart'
    show Watch;

@Configuration()
class A2uiConfiguration {
  @Bean()
  A2uiComponent<QuizComponent> quiz(QuizSelections selections) =>
      A2uiComponent(name: 'Quiz', (quiz, ui) {
        selections.quiz = quiz;
        return Builder(
          builder: (context) => Column(
            children: [
              Padding(
                padding: const .all(20),
                child: SnapBox(
                  style: context.theme.styles.quizTitle,
                  labels: [
                    SnapLabel(
                      quiz.title,
                      style: context.theme.typography.titleMedium,
                    ),
                  ],
                ),
              ),
              ...ui.children(quiz.cards),
            ],
          ),
        );
      });

  @Bean()
  A2uiComponent<QuizCardComponent> quizCard(QuizSelections selections) =>
      A2uiComponent(
        name: 'QuizCard',
        (card, ui) => Builder(
          builder: (context) {
            final cards = ui.parent<QuizComponent>()?.cards ?? [card];
            final number =
                cards.indexWhere((c) => c.question == card.question) + 1;
            final answers = ui.children(card.answers);
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                spacing: 10,
                children: [
                  SnapBox(
                    style: context.theme.styles.quizCard,
                    labels: [
                      SnapLabel(
                        '$number/${cards.length}',
                        style: context.theme.typography.titleLarge,
                        accent: true,
                      ),
                      SnapLabel(
                        card.question,
                        style: context.theme.typography.titleLarge,
                      ),
                    ],
                  ),
                  for (final i in selections.orderOf(card)) answers[i],
                ],
              ),
            );
          },
        ),
      );

  @Bean()
  A2uiComponent<QuizAnswerComponent> quizAnswer(QuizSelections selections) =>
      A2uiComponent(name: 'QuizAnswer', (answer, ui) {
        final card = ui.parent<QuizCardComponent>()!;
        final number = selections.numberOf(card, answer);
        return Watch(
          (context) => SnapBox(
            style: context.theme.styles.answer,
            selected: selections.isPicked(card, answer.answer),
            width: double.infinity,
            center: false,
            onPressed: ui.run(answer.onPick),
            labels: [
              SnapLabel(
                '$number. ${answer.answer}',
                style: context.theme.typography.titleMedium,
              ),
            ],
          ),
        );
      });

  @Bean()
  A2uiActionHandler<PickAnswer> pickAnswer(QuizSelections selections) =>
      A2uiActionHandler(
        (_, event) => selections.pick(
          event.parent<QuizCardComponent>()!,
          event.source<QuizAnswerComponent>()!.answer,
        ),
      );
}
