import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/shared/shared.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';

@ScreenRoute.notFound()
class ErrorPage extends StatelessWidget {
  const ErrorPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      crossAxisAlignment: .center,
      spacing: 25,
      children: [
        NeonText(
          'Something went wrong',
          style: context.theme.typography.headlineSmall,
          flicker: true,
          neon: context.theme.tokens.message.warning,
        ),
        const MenuButton(),
      ],
    );
  }
}
