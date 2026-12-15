import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart'
    show IntrospectedObject, ToString;

@ToString()
class QuizQuestion with IntrospectedObject {
  final String question;
  final List<String> answers;
  final int correctAnswerIndex;

  QuizQuestion({
    required this.question,
    required this.answers,
    required this.correctAnswerIndex,
  });

  bool isCorrectAnswer(String answer) {
    final index = answers.indexOf(answer);
    return index == correctAnswerIndex;
  }
}

@ToString()
class QuizStats with IntrospectedObject {
  final String model;
  final Duration duration;
  final int inputTokens;
  final int answerTokens;
  final int cachedTokens;

  const QuizStats({
    required this.model,
    required this.duration,
    required this.inputTokens,
    required this.answerTokens,
    this.cachedTokens = 0,
  });

  String get seconds => (duration.inMilliseconds / 1000).toStringAsFixed(1);

  String get summary =>
      '$model · $seconds s · $inputTokens input + $answerTokens answer tokens'
      '${cachedTokens > 0 ? ' · $cachedTokens cached' : ''}';

  QuizStats operator +(QuizStats other) => QuizStats(
    model: other.model,
    duration: duration + other.duration,
    inputTokens: inputTokens + other.inputTokens,
    answerTokens: answerTokens + other.answerTokens,
    cachedTokens: cachedTokens + other.cachedTokens,
  );
}

@ToString()
class QuizModel with IntrospectedObject {
  final String id;
  final String title;
  final List<QuizQuestion> questions;
  final QuizStats? stats;

  QuizModel({
    required this.id,
    required this.title,
    required this.questions,
    this.stats,
  });
}
