import 'dart:convert';
import 'dart:math';

import 'package:uuid/v4.dart';

// {
//  "title": "__title__"
//  "questions": [
//     {
//        "question": "__generated_question__",
//        "answers": ["__answer_1__", "__answer_2__", "__answer_3__"],
//        "correctAnswerIndex": __correct_answer_index__
//     }
//  ]
// }
class QuizQuestion {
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

  @override
  String toString() {
    return 'QuizQuestion(question: "$question", answers: $answers, correctAnswerIndex: $correctAnswerIndex)';
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final question = json['question'] as String;
    final answers = List<String>.from(json['answers'] as List);
    final correctAnswerIndex = json['correctAnswerIndex'] as int;

    final correctAnswer = answers[correctAnswerIndex];
    answers.shuffle(Random());
    final newCorrectIndex = answers.indexOf(correctAnswer);

    return QuizQuestion(
      question: question,
      answers: answers,
      correctAnswerIndex: newCorrectIndex,
    );
  }
}

class QuizModel {
  final String id;
  final String title;
  final List<QuizQuestion> quesions;

  QuizModel({
    required this.id,
    required this.title,
    required this.quesions,
  });

  factory QuizModel.fromJsonString(
    String jsonString,
  ) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    final title = json['title'] as String;
    final questionsJson = json['questions'] as List;
    final questions = questionsJson
        .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
        .toList();

    return QuizModel(
      title: title,
      quesions: questions,
      id: UuidV4().generate(),
    );
  }

  @override
  String toString() {
    final questionsStr = quesions
        .map((q) => q.toString())
        .join(',\n  ');
    return 'QuizModel(id: "$id", title: "$title", questions: [\n  $questionsStr\n])';
  }
}
