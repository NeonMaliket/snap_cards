import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/shared/glitch_transition.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';

@SpringBootApplication()
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final glitch = await ui.FragmentProgram.fromAsset('shaders/glitch.frag');
  ContentTransitions.register(
    'glitch',
    (child, animation) =>
        GlitchTransition(program: glitch, animation: animation, child: child),
  );
  runApp(SpringApplicationWidget(application: () => springApplication));
}
