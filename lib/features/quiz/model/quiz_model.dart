import 'dart:convert';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:snap_cards/src/bindings/signals/signals.dart';
import 'package:uuid/v4.dart';

enum QuizFileType { pdf, img }

class QuizParams {
  final PlatformFile file;
  final QuizFileType fileType;

  QuizParams({required this.file, required this.fileType});
}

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

  factory QuizQuestion.fromEntity(QuizQuestionEntity entity) {
    return QuizQuestion(
      question: entity.question,
      answers: entity.answers,
      correctAnswerIndex: entity.correctAnswerIndex,
    );
  }

  QuizQuestionEntity toEntity() {
    return QuizQuestionEntity(
      question: question,
      answers: answers,
      correctAnswerIndex: correctAnswerIndex,
    );
  }
}

class QuizModel {
  final String id;
  final String title;
  final List<QuizQuestion> questions;

  QuizModel({
    required this.id,
    required this.title,
    required this.questions,
  });

  factory QuizModel.fromJsonString(String jsonString) {
    debugPrint('Model response:\n$jsonString');
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    final title = json['title'] as String;
    final questionsJson = json['questions'] as List;
    if (questionsJson.isEmpty) {
      throw Exception('Quiz has no questions');
    }
    final questions = questionsJson
        .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
        .toList();

    return QuizModel(
      title: title,
      questions: questions,
      id: UuidV4().generate(),
    );
  }

  @override
  String toString() {
    final questionsStr = questions
        .map((q) => q.toString())
        .join(',\n  ');
    return 'QuizModel(id: "$id", title: "$title", questions: [\n  $questionsStr\n])';
  }

  factory QuizModel.fromEntity(QuizModelEntity entity) {
    return QuizModel(
      id: entity.id,
      title: entity.title,
      questions: entity.questions
          .map(QuizQuestion.fromEntity)
          .toList(),
    );
  }

  QuizModelEntity toEntity() {
    return QuizModelEntity(
      id: id,
      title: title,
      questions: questions.map((q) => q.toEntity()).toList(),
    );
  }
}
