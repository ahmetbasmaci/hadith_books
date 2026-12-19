import 'package:flutter/material.dart';

import '../../core.dart';

class AnimatedIconParent extends StatelessWidget {
  const AnimatedIconParent({
    super.key,
    required this.child,
    required this.onPressed,
    required this.color,
  });

  final Widget child;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Material(
      color: color.withValues(alpha: isDark ? 0.16 : 0.09),
      borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (widget, animation) {
                return ScaleTransition(
                  scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                  child: FadeTransition(opacity: animation, child: widget),
                );
              },
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
