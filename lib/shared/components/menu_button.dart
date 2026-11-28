import 'package:flutter/material.dart';
import 'package:snap_cards/shared/components/snap_button.dart';

class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SnapButton(
      title: 'Main Menu',
      height: 50,
      color: Colors.teal,
      onClick: () {
        Navigator.popUntil(context, ModalRoute.withName('/'));
      },
    );
  }
}
