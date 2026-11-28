import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rinf/rinf.dart';
import 'package:snap_cards/features/ai/installer.dart';
import 'package:snap_cards/features/ai/local_ai.dart';
import 'package:snap_cards/features/ai/signals.dart';
import 'package:snap_cards/snap_cards_application.dart';
import 'package:snap_cards/src/bindings/bindings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await initializeRust(assignRustSignal);
  final dir = await getApplicationDocumentsDirectory();
  AppInitSignal(root: dir.path).sendSignalToRust();
  useLocalAi.value = await LocalAi.instance.isLocalModelAvailable();
  unawaited(install());
  runApp(const SnapCardsApplication());
}
