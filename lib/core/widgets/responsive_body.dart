import 'package:flutter/material.dart';

class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.bottomSafeArea = true,
  });

  final Widget child;
  final bool bottomSafeArea;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: bottomSafeArea,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: child,
      ),
    ),
  );
}

bool useStackedTile(BuildContext context, double width) =>
    width < 315 || MediaQuery.textScalerOf(context).scale(14) > 21;
