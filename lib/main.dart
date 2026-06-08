import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rinf/rinf.dart';
import 'package:snap_cards/features/gemma/gemma_service.dart';
import 'package:snap_cards/snap_cards_application.dart';

import 'src/bindings/bindings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeRust(assignRustSignal);
  final dir = await getApplicationDocumentsDirectory();
  AppInitSignal(root: dir.path).sendSignalToRust();
  GemmaService.instance.install();
  runApp(const SnapCardsApplication());
}
