import 'package:snap_cards/spring_gen/log.spring.dart';
import 'package:snap_cards/src/data/repository/quiz_generation_repository.dart';
import 'package:snap_cards/src/data/repository/quiz_repository.dart';
import 'package:snap_cards/src/features/quiz/mapping/quiz_history_mapper.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:spring_boot_starter_data/spring_boot_starter_data.dart';

@Service()
@Log()
class QuizHistory {
  QuizHistory(this._quizzes, this._generations, this._mapper);

  final QuizRepository _quizzes;
  final QuizGenerationRepository _generations;
  final QuizHistoryMapper _mapper;

  Future<List<QuizModel>> all() async {
    final generations = {
      for (final generation in await _generations.findAll())
        generation.quizId: generation,
    };
    return [
      for (final quiz in await _quizzes.findAll())
        _mapper.toModel(
          quiz,
          switch (generations[quiz.id]) {
            final generation? => _mapper.toStats(generation),
            null => null,
          },
        ),
    ];
  }

  @Transactional()
  Future<void> save(QuizModel quiz) async {
    await _quizzes.save(_mapper.toEntity(quiz));
    if (quiz.stats case final stats?) {
      await _generations.save(_mapper.toGeneration(stats, quiz.id));
    }
    final count = quiz.questions.length;
    log.info('Saved «${quiz.title}»: $count question${count == 1 ? '' : 's'}');
  }
}
