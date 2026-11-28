import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/shared/shared.dart';

class SnapSwitch extends StatelessWidget {
  const SnapSwitch({
    super.key,
    this.color = Colors.green,
    this.width = 310,
    this.height = 50,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final Color color;
  final double width;
  final double height;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final activeColor = value ? color : Colors.grey;
    return AnimatedGestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        decoration: decoration(activeColor),
        width: width,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Text(
              title,
              style: GoogleFonts.indieFlower(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: activeColor,
              ),
            ),
            const Spacer(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              width: 44,
              height: 24,
              decoration: decoration(activeColor),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOut,
                alignment: value
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
