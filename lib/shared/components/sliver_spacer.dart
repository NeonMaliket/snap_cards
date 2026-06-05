import 'package:flutter/widgets.dart';

class SliverSpacer extends StatelessWidget {
  const SliverSpacer({
    super.key,
    this.height = 0,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: height,
      ),
    );
  }
}
