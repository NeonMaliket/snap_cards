import 'package:snap_cards/src/data/entity/quiz_entity.dart';
import 'package:spring_boot_starter_data/spring_boot_starter_data.dart';

@Table('quiz_generations')
class QuizGenerationEntity {
  QuizGenerationEntity({
    required this.quizId,
    required this.model,
    required this.inputTokens,
    required this.answerTokens,
    required this.cachedTokens,
    required this.generationMs,
    this.version = 0,
  });

  @Id()
  @Reference(QuizEntity)
  @OnDelete(OnDeleteAction.cascade)
  String quizId;

  String model;

  int inputTokens;

  int answerTokens;

  int cachedTokens;

  int generationMs;

  @Version()
  int version;
}
