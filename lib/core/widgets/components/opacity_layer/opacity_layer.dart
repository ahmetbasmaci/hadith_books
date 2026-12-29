import 'package:flutter/material.dart';

import '../../../core.dart';

class OpacityLayer extends StatelessWidget {
  const OpacityLayer({
    super.key,
    required this.useTopOpacityContainer,
    required this.useBottomOpacityContainer,
    required this.child,
    this.color,
    this.height,
    this.startOpacity,
    this.useBottomnavigationBarMargin = false,
  });

  final Widget child;
  final bool useTopOpacityContainer;
  final bool useBottomOpacityContainer;
  final Color? color;
  final double? height;
  final double? startOpacity;
  final bool useBottomnavigationBarMargin;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = color ?? context.themeColors.background;
    final double effectiveHeight = height ?? 16;
    final double effectiveOpacity = startOpacity ?? 0.35;

    return Stack(
      children: [
        child,
        if (useTopOpacityContainer)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: OpacityContainer(
                color: effectiveColor,
                upToDown: true,
                height: effectiveHeight,
                startOpacity: effectiveOpacity,
              ),
            ),
          ),
        if (useBottomOpacityContainer)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: OpacityContainer(
                color: effectiveColor,
                upToDown: false,
                height: effectiveHeight,
                startOpacity: effectiveOpacity,
              ),
            ),
          ),
      ],
    );
  }
}
