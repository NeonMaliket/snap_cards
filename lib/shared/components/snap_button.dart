import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/shared/shared.dart';

class SnapButton extends StatelessWidget {
  const SnapButton({
    super.key,
    this.color = Colors.green,
    this.width = 150,
    this.height = 150,
    required this.title,
    required this.onClick,
    this.textStyle,
  });

  final String title;
  final Color color;
  final double width;
  final double height;
  final TextStyle? textStyle;
  final Function() onClick;

  @override
  Widget build(BuildContext context) {
    return AnimatedGestureDetector(
      onTap: onClick,
      child: Container(
        alignment: Alignment.center,
        decoration: decoration(color),
        width: width,
        height: height,
        child: Text(
          title,
          style:
              textStyle ??
              GoogleFonts.indieFlower(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
        ),
      ),
    );
  }
}
