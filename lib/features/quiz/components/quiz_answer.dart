import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snap_cards/shared/shared.dart';

class QuizAnswer extends StatefulWidget {
  const QuizAnswer({
    super.key,
    required this.answer,
    required this.index,
    required this.onClick,
  });

  final int index;
  final String answer;
  final Function() onClick;

  @override
  State<QuizAnswer> createState() => _QuizAnswerState();
}

class _QuizAnswerState extends State<QuizAnswer> {
  @override
  Widget build(BuildContext context) {
    final textStyle = GoogleFonts.fredoka(
      fontSize: 20,
      fontWeight: FontWeight.w300,
      color: Colors.white,
    );
    return AnimatedGestureDetector(
      onTap: widget.onClick,
      child: Container(
        padding: .all(10),
        decoration: decoration(Colors.blueGrey),
        width: .infinity,
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: Text(
                "${widget.index + 1}. ",
                style: textStyle,
              ),
            ),
            Expanded(
              flex: 9,
              child: Text(
                widget.answer,
                style: textStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
