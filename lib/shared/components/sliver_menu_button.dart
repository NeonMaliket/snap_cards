import 'package:flutter/material.dart';
import 'package:snap_cards/shared/components/menu_button.dart';

class SliverMenuButton extends StatelessWidget {
  const SliverMenuButton({super.key});
  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: MenuButton(),
    );
  }
}
