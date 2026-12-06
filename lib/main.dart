import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';

@SpringBootApplication()
void main() => runApp(
  SpringApplicationWidget(application: () => springApplication),
);
