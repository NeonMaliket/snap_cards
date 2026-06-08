import 'dart:collection';

import 'package:file_picker/file_picker.dart';
import 'package:signals/signals.dart';
import 'package:snap_cards/features/quiz/model/quiz_model.dart';
import 'package:snap_cards/features/quiz/model/quiz_report.dart';
import 'package:snap_cards/src/bindings/signals/signals.dart';

final selectedFiles = signal<List<PlatformFile>>(
  [],
);

final lastQuiz = signal<QuizModel?>(null);
final quizReport = signal(Queue<QuizReport>());

final quizHistory = streamSignal(
  () async* {
    LoadQuizHistoryRequestSignal().sendSignalToRust();
    await for (final s in LoadQuizHistorySignal.rustSignalStream) {
      yield s.message.history.map(QuizModel.fromEntity).toList();
    }
  },
  options: AsyncSignalOptions(
    initialValue: <QuizModel>[],
    lazy: false,
  ),
);
