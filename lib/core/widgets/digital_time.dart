import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

class DigitalTime extends StatelessWidget {
  const DigitalTime(this.value, {super.key, this.color, this.fontSize});

  final String value;
  final Color? color;
  final double? fontSize;

  @override
  Widget build(BuildContext context) => Semantics(
    label: value,
    excludeSemantics: true,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        value,
        maxLines: 1,
        style: AppTypography.digitalDisplay.copyWith(
          fontSize: fontSize,
          color: color,
        ),
      ),
    ),
  );
}
