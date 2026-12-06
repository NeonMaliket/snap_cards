import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/src/features/quiz/model/quiz_report.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Component()
class QuizSession {
  QuizModel? lastQuiz;
  List<QuizReport> report = const [];
  QuizStats? stats;
}
