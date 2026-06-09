import 'package:signals/signals.dart';

final gemmaInstalled = Signal(false);
final instalationProgress = Signal<int>(0);
final gemmaInstallError = Signal<String?>(null);
