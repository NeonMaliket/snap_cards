import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:signals/signals_flutter.dart';
import 'package:snap_cards/shared/shared.dart';

class QuizAnswer extends SignalStatefulWidget {
  const QuizAnswer({
    super.key,
    required this.answer,
    required this.index,
    required this.onAnswer,
    required this.isCorrect,
    this.showResult = true,
    this.selected = false,
  });

  final bool showResult;
  final bool selected;
  final bool isCorrect;
  final int index;
  final String answer;
  final Function() onAnswer;

  @override
  State<QuizAnswer> createState() => _QuizAnswerState();
}

class _QuizAnswerState extends State<QuizAnswer> {
  static final Color _defaultColor = Colors.blueGrey;
  final Signal<Color> _color = signal(_defaultColor);
  late final EffectCleanup _effectCleanup;

  @override
  void initState() {
    super.initState();
    _effectCleanup = effect(() {
      final color = _color.value;
      if (color != _defaultColor) {
        Future.delayed(
          Duration(milliseconds: 250),
        ).then((_) {
          _color.value = _defaultColor;
        });
      }
    });
  }

  @override
  void dispose() {
    _effectCleanup();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = GoogleFonts.fredoka(
      fontSize: 20,
      fontWeight: FontWeight.w300,
      color: Colors.white,
    );
    return AnimatedGestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 350),
        padding: .all(10),
        decoration: decoration(_currentColor()),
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

  Color _currentColor() {
    if (widget.showResult) {
      return _color.value;
    }
    return widget.selected ? Colors.lightBlue : _defaultColor;
  }

  void onTap() {
    widget.onAnswer();
    if (widget.showResult) {
      _color.value = widget.isCorrect ? Colors.green : Colors.red;
    }
  }
}
