import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/data/entity/quiz_entity.dart';
import 'package:snap_cards/src/data/entity/quiz_generation_entity.dart';
import 'package:snap_cards/src/data/repository/quiz_generation_repository.dart';
import 'package:snap_cards/src/data/repository/quiz_repository.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:spring_boot_starter_data/spring_boot_starter_data.dart';

@Service()
@Log()
class QuizHistory {
  QuizHistory(this._quizzes, this._generations);

  final QuizRepository _quizzes;
  final QuizGenerationRepository _generations;

  Future<List<QuizModel>> all() async {
    final generations = {
      for (final generation in await _generations.findAll())
        generation.quizId: generation,
    };
    return [
      for (final quiz in await _quizzes.findAll())
        quiz.toModel(generations[quiz.id]?.toStats()),
    ];
  }

  @Transactional()
  Future<void> save(QuizModel quiz) async {
    await _quizzes.save(quiz.toEntity());
    if (quiz.stats case final stats?) {
      await _generations.save(stats.toEntity(quiz.id));
    }
    final count = quiz.questions.length;
    log.info('Saved «${quiz.title}»: $count question${count == 1 ? '' : 's'}');
  }
}

extension on QuizEntity {
  QuizModel toModel(QuizStats? stats) =>
      QuizModel(id: id, title: title, questions: questions, stats: stats);
}

extension on QuizModel {
  QuizEntity toEntity() =>
      QuizEntity(id: id, title: title, questions: questions);
}

extension on QuizGenerationEntity {
  QuizStats toStats() => QuizStats(
    model: model,
    duration: Duration(milliseconds: generationMs),
    inputTokens: inputTokens,
    answerTokens: answerTokens,
    cachedTokens: cachedTokens,
  );
}

extension on QuizStats {
  QuizGenerationEntity toEntity(String quizId) => QuizGenerationEntity(
    quizId: quizId,
    model: model,
    inputTokens: inputTokens,
    answerTokens: answerTokens,
    cachedTokens: cachedTokens,
    generationMs: duration.inMilliseconds,
  );
}
