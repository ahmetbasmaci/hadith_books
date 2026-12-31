import 'package:flutter/material.dart';

import '../../core.dart';

/// Unified calm ghost icon button used across all action toolbars.
/// No rainbow square backgrounds; subtle neutral/primary tint only when active.
class AnimatedIconParent extends StatelessWidget {
  const AnimatedIconParent({
    super.key,
    required this.child,
    required this.onPressed,
    required this.color,
    this.isActive = false,
  });

  final Widget child;
  final VoidCallback onPressed;
  final Color color;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final radius = BorderRadius.circular(AppSizes.smallBorderRadius);

    return Material(
      color: isActive
          ? colors.primary.withValues(alpha: isDark ? 0.16 : 0.09)
          : Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        splashColor: colors.primary.withValues(alpha: 0.12),
        highlightColor: colors.primary.withValues(alpha: 0.07),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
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
