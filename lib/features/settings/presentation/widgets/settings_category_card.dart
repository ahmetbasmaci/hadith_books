import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Unified rounded navigation card used across the Settings hub and nested sub-pages.
/// Uses a single calm scholarly icon identity across all categories.
class SettingsCategoryCard extends StatelessWidget {
  const SettingsCategoryCard({
    super.key,
    required this.icon,
    this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.trailingIcon = Icons.arrow_forward_ios_rounded,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? badge;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final resolvedIconColor = iconColor ?? colors.primary;
    final radius = BorderRadius.circular(AppSizes.smallBorderRadius + 4);

    return Material(
      color: colors.surface,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: colors.natural.withValues(alpha: isDark ? 0.2 : 0.14),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: colors.natural.withValues(alpha: isDark ? 0.24 : 0.18),
                    width: 0.7,
                  ),
                ),
                child: Icon(icon, color: resolvedIconColor, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.4),
                    ),
                  ],
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                badge!,
              ],
              const SizedBox(width: 8),
              Icon(trailingIcon, size: 15, color: colors.natural),
            ],
          ),
        ),
      ),
    );
  }
}
