import 'package:flutter/widgets.dart';

BoxDecoration decoration(Color color) {
  return BoxDecoration(
    color: color.withAlpha(50),
    border: Border.all(color: color),
    borderRadius: const BorderRadius.all(Radius.circular(5)),
  );
}
