import 'dart:collection';

import 'package:file_picker/file_picker.dart';
import 'package:signals/signals.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/model/quiz_report.dart';

final selectedFiles = signal<List<PlatformFile>>(
  [],
);

final lastQuiz = signal<QuizModel?>(null);
final quizReport = signal(Queue<QuizReport>());
final quizHistory = signal(<QuizModel>[]);
