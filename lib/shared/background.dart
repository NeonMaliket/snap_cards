import 'package:flutter/widgets.dart';
import 'package:snap_cards/gen/assets.gen.dart';

class Background extends StatelessWidget {
  const Background({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          fit: .cover,
          opacity: 0.6,
          image: Assets.img.bg.provider(),
        ),
      ),
      child: child,
    );
  }
}
