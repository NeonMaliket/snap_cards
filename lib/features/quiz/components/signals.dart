import 'dart:collection';

import 'package:signals/signals_hooks.dart';
import 'package:snap_cards/features/quiz/model/history_log.dart';

final historyLogs = signal(Queue<HistoryLog>());
