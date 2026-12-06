import 'package:snap_cards/src/features/quiz/model/quiz_model.dart';
import 'package:spring_boot_starter_data/spring_boot_starter_data.dart';

@Table('quizzes')
class QuizEntity {
  QuizEntity({
    required this.id,
    required this.title,
    required this.questions,
    this.version = 0,
  });

  @Id()
  String id;

  String title;

  @Json()
  List<QuizQuestion> questions;

  @Version()
  int version;
}
