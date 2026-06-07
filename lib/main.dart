import 'package:flutter/widgets.dart';
import 'package:rinf/rinf.dart';
import 'package:snap_cards/features/gemma/gemma_service.dart';
import 'package:snap_cards/snap_cards_application.dart';

import 'src/bindings/bindings.dart';

Future<void> main() async {
  await initializeRust(assignRustSignal);
  WidgetsFlutterBinding.ensureInitialized();
  GemmaService.instance.install();
  runApp(const SnapCardsApplication());
}
