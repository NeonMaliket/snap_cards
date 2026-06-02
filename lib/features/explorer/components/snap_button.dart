import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SnapButton extends StatefulWidget {
  const SnapButton({
    super.key,
    this.color = Colors.green,
    this.width = 150,
    this.height = 150,
    required this.title,
    required this.onClick,
  });

  final String title;
  final Color color;
  final double width;
  final double height;
  final Function() onClick;

  @override
  State<SnapButton> createState() => _SnapButtonState();
}

class _SnapButtonState extends State<SnapButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onClick,
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: _pressed
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.color.withAlpha(50),
            border: Border.all(color: widget.color),
            borderRadius: const BorderRadius.all(Radius.circular(5)),
          ),
          width: widget.width,
          height: widget.height,
          child: Text(
            widget.title,
            style: GoogleFonts.indieFlower(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: widget.color,
            ),
          ),
        ),
      ),
    );
  }
}
