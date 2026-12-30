import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../src/injection_manager.dart';
import '../../../features.dart';

class HadithShareCardCanvas extends StatelessWidget {
  const HadithShareCardCanvas({
    super.key,
    required this.hadith,
    required this.bookEntity,
    required this.template,
    required this.format,
    required this.hideSanad,
    required this.fontFamily,
    required this.fontSize,
    this.overrideDisplayText,
    this.slideIndex,
    this.totalSlides,
  });

  final HadithEntity hadith;
  final HadithBookEntity bookEntity;
  final HadithCardTemplate template;
  final HadithCardFormat format;
  final bool hideSanad;
  final String fontFamily;
  final double fontSize;
  final String? overrideDisplayText;
  final int? slideIndex;
  final int? totalSlides;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final rawText = overrideDisplayText ??
        (isArabic
            ? hadith.arabic
            : (hadith.english.text.isNotEmpty ? hadith.english.text : hadith.arabic));
    final displayText = (overrideDisplayText == null && isArabic)
        ? HadithTextParser.formatText(rawText, hideSanad: hideSanad)
        : rawText;

    final grade = InjectionManager.instance.hadithGradeService.getGrade(
      hadith.bookId,
      hadith.id,
      arabicText: hadith.arabic,
      gradeCode: hadith.gradeCode,
      scholarCode: hadith.scholarCode,
    );
    final bookName = HadithLocalizationHelper.getBookName(bookEntity);
    final chapterEntity = bookEntity.chapters.firstWhere(
      (element) => element.id == hadith.chapterId,
      orElse: () => ChapterEntity.empty(),
    );
    final chapterTitle = (isArabic ? chapterEntity.arabic : chapterEntity.english).trim();
    final babTitle = HadithLocalizationHelper.getBabTitleForHadith(
      hadith,
      chapterTitle: chapterTitle,
    );
    final breadcrumbParts = <String>[
      if (chapterTitle.isNotEmpty) chapterTitle,
      if (babTitle.isNotEmpty) babTitle,
    ];
    final breadcrumb = breadcrumbParts.join(' - ');
    final minHeight = format == HadithCardFormat.story ? 580.0 : 360.0;
    final showSlideBadge = totalSlides != null && totalSlides! > 1 && slideIndex != null;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        width: 360,
        constraints: BoxConstraints(minHeight: minHeight),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: template.backgroundGradient,
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: template.frameBorder.withValues(alpha: 0.55),
              width: 1.4,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top decorative header
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 28,
                        height: 1.2,
                        color: template.accent.withValues(alpha: 0.55),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'ﷺ',
                          style: TextStyle(
                            color: template.accent,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        width: 28,
                        height: 1.2,
                        color: template.accent.withValues(alpha: 0.55),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: template.badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$bookName • #${hadith.id}',
                          style: TextStyle(
                            fontFamily: AppFontsEnum.naskh.name,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: template.accent,
                          ),
                        ),
                      ),
                      if (grade != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: template.badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            grade.label(isArabic),
                            style: TextStyle(
                              fontFamily: AppFontsEnum.naskh.name,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: template.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (breadcrumb.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      breadcrumb,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFontsEnum.naskh.name,
                        fontSize: 10.5,
                        color: template.secondaryText,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              _buildFormattedHadithText(
                rawText: rawText,
                displayText: displayText,
                isArabic: isArabic,
                fontSize: fontSize,
              ),
              const SizedBox(height: 18),
              // Footer brand watermark + optional carousel slide indicator
              Column(
                children: [
                  Divider(
                    height: 16,
                    thickness: 0.8,
                    color: template.frameBorder.withValues(alpha: 0.25),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          AppImages.appLogo,
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        ShareCardStrings.appWatermark(isArabic),
                        style: TextStyle(
                          fontFamily: AppFontsEnum.naskh.name,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: template.secondaryText,
                        ),
                      ),
                      if (showSlideBadge) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: template.badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${slideIndex! + 1} / $totalSlides',
                            style: TextStyle(
                              fontFamily: AppFontsEnum.naskh.name,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: template.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormattedHadithText({
    required String rawText,
    required String displayText,
    required bool isArabic,
    required double fontSize,
  }) {
    final baseStyle = TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      height: isArabic ? 1.85 : 1.55,
      color: template.primaryText,
    );

    if (!isArabic) {
      return Text(
        displayText,
        textAlign: TextAlign.center,
        style: baseStyle,
      );
    }

    final shouldHide = overrideDisplayText == null && hideSanad;
    final parsed = HadithTextParser.parseArabic(rawText);
    final hasNonSanad = parsed.any((s) => s.type != HadithSegmentType.sanad);
    final filtered = (shouldHide && hasNonSanad)
        ? parsed.where((s) => s.type != HadithSegmentType.sanad).toList()
        : parsed;

    final trimRegex = RegExp(r'^[\s،,؛:.\-—]+');
    final spans = <TextSpan>[];
    for (int i = 0; i < filtered.length; i++) {
      String txt = filtered[i].text;
      if (i == 0 && shouldHide) txt = txt.replaceFirst(trimRegex, '');
      if (txt.isEmpty) continue;
      TextStyle style = baseStyle;
      if (filtered[i].type == HadithSegmentType.sanad) {
        style = baseStyle.copyWith(
          color: template.secondaryText,
          fontSize: fontSize * 0.88,
        );
      } else if (filtered[i].type == HadithSegmentType.propheticSpeech) {
        style = baseStyle.copyWith(
          color: template.propheticText,
          fontWeight: FontWeight.w700,
        );
      }
      spans.add(TextSpan(text: txt, style: style));
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.center,
    );
  }
}
