import 'package:snap_cards/src/data/entity/quiz_entity.dart';
import 'package:snap_cards/src/data/entity/quiz_generation_entity.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:spring_boot_starter_data/spring_boot_starter_data.dart';

@Mapper(unmappedTargetPolicy: ReportingPolicy.error)
abstract class QuizHistoryMapper {
  @PropertyMapping(target: 'id', source: 'quiz.id')
  @PropertyMapping(target: 'title', source: 'quiz.title')
  @PropertyMapping(target: 'questions', source: 'quiz.questions')
  @PropertyMapping(target: 'stats', source: 'stats')
  QuizModel toModel(QuizEntity quiz, QuizStats? stats);

  @PropertyMapping(target: 'version', ignore: true)
  QuizEntity toEntity(QuizModel quiz);

  @PropertyMapping(
    target: 'duration',
    source: 'generationMs',
    qualifiedByName: ['milliseconds'],
  )
  QuizStats toStats(QuizGenerationEntity generation);

  @PropertyMapping(target: 'quizId', source: 'quizId')
  @PropertyMapping(target: 'model', source: 'stats.model')
  @PropertyMapping(target: 'inputTokens', source: 'stats.inputTokens')
  @PropertyMapping(target: 'answerTokens', source: 'stats.answerTokens')
  @PropertyMapping(target: 'cachedTokens', source: 'stats.cachedTokens')
  @PropertyMapping(
    target: 'generationMs',
    source: 'stats.duration',
    qualifiedByName: ['inMilliseconds'],
  )
  @PropertyMapping(target: 'version', ignore: true)
  QuizGenerationEntity toGeneration(QuizStats stats, String quizId);

  @NamedMapping('milliseconds')
  Duration toDuration(int milliseconds) => Duration(milliseconds: milliseconds);

  @NamedMapping('inMilliseconds')
  int toMilliseconds(Duration duration) => duration.inMilliseconds;
}
