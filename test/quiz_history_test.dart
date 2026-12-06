import 'package:flutter_test/flutter_test.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/src/features/quiz/service/quiz_history.dart';
import 'package:spring_boot_starter_test/spring_boot_starter_test.dart';

import 'spring_gen/quiz_history.test.spring.dart';

final question = QuizQuestion(
  question: 'What is the capital of France?',
  answers: ['Berlin', 'Paris', 'Rome'],
  correctAnswerIndex: 1,
);

const stats = QuizStats(
  model: 'Apple Foundation Models',
  duration: Duration(milliseconds: 12345),
  inputTokens: 900,
  answerTokens: 400,
  cachedTokens: 2500,
);

@SpringBootTest()
@ActiveProfiles(['test'])
class QuizHistoryTest {
  @Autowired()
  late QuizHistory history;

  @Test('a quiz is stored with the generation it came from')
  Future<void> storesStats() async {
    await history.save(
      QuizModel(id: 'a', title: 'A', questions: [question], stats: stats),
    );
    await history.save(QuizModel(id: 'b', title: 'B', questions: [question]));

    final quizzes = {for (final quiz in await history.all()) quiz.id: quiz};
    expect(quizzes['a']!.stats!.inputTokens, 900);
    expect(quizzes['a']!.stats!.cachedTokens, 2500);
    expect(quizzes['a']!.stats!.duration, stats.duration);
    expect(quizzes['a']!.questions.single.answers, question.answers);
    expect(quizzes['b']!.stats, isNull);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  runSpringTests();
}
