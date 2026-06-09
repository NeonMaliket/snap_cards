import 'package:flutter/widgets.dart';
import 'package:signals/signals_hooks.dart';

class AnimatedGestureDetector extends SignalStatefulWidget {
  const AnimatedGestureDetector({
    super.key,
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  State<AnimatedGestureDetector> createState() =>
      _AnimatedGestureDetectorState();
}

class _AnimatedGestureDetectorState
    extends State<AnimatedGestureDetector> {
  final _pressed = signal(false);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressed.value = true,
      onTapUp: (_) => _pressed.value = false,
      onTapCancel: () => _pressed.value = false,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed.value ? 0.93 : 1.0,
        duration: _pressed.value
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
