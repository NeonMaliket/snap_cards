import 'package:flutter/widgets.dart';
import 'package:snap_cards/features/gemma/gemma_service.dart';
import 'package:snap_cards/snap_cards_application.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GemmaService.instance.install();
  runApp(const SnapCardsApplication());
}
