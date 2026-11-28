import 'package:signals/signals.dart';

final useLocalAi = Signal(false);
final useGemma = Signal(false);
final useGenAi = Signal(false);

final gemmaInstalled = Signal(false);
final instalationProgress = Signal<int>(0);
final gemmaInstallError = Signal<String?>(null);
