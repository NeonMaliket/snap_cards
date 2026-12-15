import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

class NeonText extends StatefulWidget {
  const NeonText(
    this.text, {
    super.key,
    required this.style,
    required this.neon,
    this.flicker = false,
  });

  final String text;
  final TextStyle style;
  final Color neon;
  final bool flicker;

  @override
  State<NeonText> createState() => _NeonTextState();
}

class _NeonTextState extends State<NeonText> {
  static const _stutter = [60, 90, 40, 140, 50];

  final _random = Random();
  Timer? _timer;
  var _lit = true;

  @override
  void initState() {
    super.initState();
    if (widget.flicker) {
      _wait();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wait() => _timer = Timer(
    Duration(milliseconds: 2000 + _random.nextInt(4000)),
    () => _blink(0),
  );

  void _blink(int step) {
    if (!mounted) {
      return;
    }
    if (step == _stutter.length || MediaQuery.disableAnimationsOf(context)) {
      setState(() => _lit = true);
      _wait();
      return;
    }
    setState(() => _lit = !_lit);
    _timer = Timer(
      Duration(milliseconds: _stutter[step]),
      () => _blink(step + 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final neon = widget.neon;
    final glow = _lit ? 1.0 : 0.15;
    return Text(
      widget.text,
      textAlign: TextAlign.center,
      style: widget.style.copyWith(
        color: Color.lerp(
          neon,
          const Color(0xFFFFFFFF),
          0.4,
        )!.withValues(alpha: _lit ? 1 : 0.45),
        shadows: [
          const Shadow(color: Color(0xB3000000), blurRadius: 3),
          Shadow(color: neon.withValues(alpha: 0.75 * glow), blurRadius: 2),
          Shadow(color: neon.withValues(alpha: 0.75 * glow), blurRadius: 8),
          Shadow(color: neon.withValues(alpha: 0.6 * glow), blurRadius: 18),
          Shadow(color: neon.withValues(alpha: 0.35 * glow), blurRadius: 36),
        ],
      ),
    );
  }
}
