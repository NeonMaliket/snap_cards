import 'package:flutter/widgets.dart';
import 'package:snap_cards/spring_gen/main.spring.dart';
import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart'
    show StateStyle, StyleValues, ThemeStates, ThemeStyle;

class SnapLabel {
  const SnapLabel(this.text, {this.style, this.accent = false});

  final String text;
  final TextStyle? style;
  final bool accent;
}

class SnapBox extends StatelessWidget {
  const SnapBox({
    super.key,
    required this.style,
    required this.labels,
    this.onPressed,
    this.selected = false,
    this.error = false,
    this.width,
    this.height,
    this.center = true,
  });

  SnapBox.button(
    String title, {
    super.key,
    required this.style,
    required this.onPressed,
    this.width = 150,
    this.height = 150,
    this.selected = false,
  }) : labels = [SnapLabel(title)],
       error = false,
       center = true;

  final ThemeStyle<Object> style;
  final List<SnapLabel> labels;
  final VoidCallback? onPressed;
  final bool selected;
  final bool error;
  final double? width;
  final double? height;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    return ThemeStates(
      style: _Values(style.style),
      onPressed: onPressed,
      selected: selected,
      error: error,
      builder: (context, values) => Transform.scale(
        scale: values.number('scale'),
        child: Container(
          width: width,
          height: height,
          alignment: center ? Alignment.center : Alignment.centerLeft,
          padding: values.insets('padding'),
          decoration: BoxDecoration(
            color: values.color('fill'),
            border: Border.all(color: values.color('border')),
            borderRadius: BorderRadius.circular(values.number('radius')),
          ),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: center ? .center : .start,
            spacing: 6,
            children: [
              for (final label in labels)
                Text(
                  label.text,
                  textAlign: center ? .center : .start,
                  style: (label.style ?? typography.labelLarge).copyWith(
                    color: values.color(label.accent ? 'accent' : 'text'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _Values implements ThemeStyle<StyleValues> {
  const _Values(this.style);

  @override
  final StateStyle style;

  @override
  StyleValues view(StyleValues values) => values;
}
