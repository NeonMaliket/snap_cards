import 'dart:collection';

import 'package:file_picker/file_picker.dart';
import 'package:signals/signals.dart';
import 'package:snap_cards/features/quiz/model/history_log.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';

final selectedFiles = signal<List<PlatformFile>>(
  [],
);

final lastQuiz = signal<QuizModel>(QuizModel(quesions: []));
final historyLogs = signal(Queue<HistoryLog>());
