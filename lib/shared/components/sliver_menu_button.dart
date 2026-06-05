import 'package:flutter/material.dart';
import 'package:snap_cards/shared/components/snap_button.dart';

class SliverMenuButton extends StatelessWidget {
  const SliverMenuButton({super.key});
  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: SnapButton(
        title: 'Main Menu',
        height: 50,
        color: Colors.teal,
        onClick: () {
          Navigator.pushNamed(context, '/');
        },
      ),
    );
  }
}
