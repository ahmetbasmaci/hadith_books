import 'package:flutter/material.dart';

import '../../../../../core/core.dart';
import '../../../../../src/injection_manager.dart';
import '../../../../features.dart';

/// Compact scholarly authenticity badge (صحيح / حسن صحيح / حسن / ضعيف)
/// with scholar attribution shown on tap. Reads SQLite precomputed codes first.
class HadithGradeBadge extends StatelessWidget {
  const HadithGradeBadge({
    super.key,
    required this.bookId,
    required this.hadithId,
    this.arabicText,
    this.gradeCode,
    this.scholarCode,
    this.compact = true,
  });

  final int bookId;
  final int hadithId;
  final String? arabicText;
  final String? gradeCode;
  final String? scholarCode;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final grade = InjectionManager.instance.hadithGradeService.getGrade(
      bookId,
      hadithId,
      arabicText: arabicText,
      gradeCode: gradeCode,
      scholarCode: scholarCode,
    );
    if (grade == null) return const SizedBox.shrink();

    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    final isDark = context.isDark;

    final Color accent;
    final IconData icon;
    switch (grade.category) {
      case HadithGradeCategory.sahih:
        accent = colors.gradeSahih;
        icon = Icons.verified_rounded;
        break;
      case HadithGradeCategory.hasan:
        accent = colors.gradeHasan;
        icon = Icons.check_circle_outline_rounded;
        break;
      case HadithGradeCategory.daif:
      case HadithGradeCategory.mawdu:
        accent = colors.gradeDaif;
        icon = Icons.info_outline_rounded;
        break;
      case HadithGradeCategory.other:
        accent = colors.natural;
        icon = Icons.label_outline_rounded;
        break;
    }

    return Semantics(
      button: true,
      label: grade.fullAttribution(isArabic),
      child: Tooltip(
        message: grade.fullAttribution(isArabic),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => HadithGradeDetailsSheet.show(
            context,
            bookId: bookId,
            grade: grade,
          ),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: compact ? 3 : 4,
            ),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.45 : 0.35),
                width: 0.7,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: compact ? 12 : 14, color: accent),
                const SizedBox(width: 4),
                Text(
                  grade.label(isArabic),
                  style: AppStyles.xSmall.bold.copyWith(
                    color: accent,
                    fontSize: compact ? 10.5 : 11.5,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
