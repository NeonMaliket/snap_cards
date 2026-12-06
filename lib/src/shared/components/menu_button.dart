import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:snap_cards/src/shared/snap_box.dart';
import 'package:spring_boot_starter_flutter_navigation/spring_boot_starter_flutter_navigation.dart';

class MenuButton extends StatelessWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context) => SnapBox.button(
    'Main Menu',
    width: double.infinity,
    height: 50,
    style: context.theme.styles.menuButton,
    onPressed: () => context.route.go(ExplorerPageRoute.to()),
  );
}
