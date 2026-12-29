import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/config/local/l10n.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

class HadithContent extends StatefulWidget {
  final String content;
  final int maxLinesCount;
  final String searchText;
  final List<String>? highlightTerms;
  final bool useReadMoreProp;
  final bool useSelectible;
  final bool isPageView;
  final bool forceArabicParsing;
  const HadithContent({
    super.key,
    required this.content,
    required this.searchText,
    this.highlightTerms,
    required this.useReadMoreProp,
    required this.useSelectible,
    required this.isPageView,
    this.maxLinesCount = 5,
    this.forceArabicParsing = false,
  });

  @override
  HadithContentState createState() => HadithContentState();
}

class HadithContentState extends State<HadithContent> {
  static final RegExp multipleSpacesRegex = RegExp(r'\s{2,}');
  static final RegExp _leadingPunctTrim = RegExp(r'^[\s،,؛:.\-—]+');
  bool _isExpanded = false;

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  String _processContent(String content) {
    return content.replaceAll(multipleSpacesRegex, ' ');
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final normalTextStyle = AppStyles.hadithContentFontStyle;

        return BlocBuilder<ExpandAllOptionCubit, ExpandAllOptionState>(
          builder: (context, expandState) {
            return BlocBuilder<ReadingPreferencesCubit, ReadingPreferencesState>(
              builder: (context, readingPrefs) {
                final isArabic = widget.forceArabicParsing || context.isArabicLang;
                final cleaned = _processContent(widget.content);
                final effectiveTerms =
                    widget.highlightTerms != null && widget.highlightTerms!.isNotEmpty
                        ? widget.highlightTerms!
                        : widget.searchText.split(' ');
                final words = effectiveTerms.where((e) => e.trim().isNotEmpty).toList();

                return _contentTextWidget(
                  context: context,
                  content: cleaned,
                  constraints: constraints,
                  normalTextStyle: normalTextStyle,
                  words: words,
                  isArabic: isArabic,
                  readingPrefs: readingPrefs,
                  isExpandedAllTexts: expandState.isTextsExpanded,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _contentTextWidget({
    required BuildContext context,
    required String content,
    required BoxConstraints constraints,
    required TextStyle normalTextStyle,
    required List<String> words,
    required bool isArabic,
    required ReadingPreferencesState readingPrefs,
    required bool isExpandedAllTexts,
  }) {
    final displayText =
        isArabic ? HadithTextParser.formatText(content, hideSanad: readingPrefs.hideSanad) : content;

    final bool needsLineCheck =
        widget.useReadMoreProp && !_isExpanded && !isExpandedAllTexts && !widget.isPageView;
    bool isExceedsMaxLines = false;

    if (needsLineCheck) {
      final textPainter = _createTextPainter(displayText, normalTextStyle, context, constraints);
      isExceedsMaxLines = textPainter.didExceedMaxLines;
    } else if (widget.useReadMoreProp && (_isExpanded || isExpandedAllTexts)) {
      isExceedsMaxLines = true;
    }

    final highlightedTextStyle = normalTextStyle.copyWith(
      backgroundColor: context.themeColors.success.withValues(alpha: context.isDark ? 0.35 : 0.25),
      color: context.themeColors.onBackground,
      fontWeight: FontWeight.w700,
    );

    final showAll = _isExpanded || isExpandedAllTexts || widget.isPageView;
    final textSpans = _buildSpans(
      context: context,
      rawContent: content,
      normalTextStyle: normalTextStyle,
      highlightedTextStyle: highlightedTextStyle,
      words: words,
      isArabic: isArabic,
      readingPrefs: readingPrefs,
      maxWidth: constraints.maxWidth,
      showAll: showAll,
    );

    final readMoreTextColor =
        _isExpanded || isExpandedAllTexts ? context.themeColors.error : context.themeColors.secondary;

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: DefaultTextStyle(
        textAlign: TextAlign.justify,
        style: normalTextStyle.copyWith(color: context.themeColors.onBackground),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            widget.useSelectible
                ? SelectableText.rich(
                    TextSpan(children: textSpans),
                    selectionHeightStyle: BoxHeightStyle.max,
                    scrollPhysics: const NeverScrollableScrollPhysics(),
                    textAlign: TextAlign.justify,
                    maxLines: widget.useReadMoreProp ? (showAll ? null : widget.maxLinesCount) : null,
                    minLines: 1,
                  )
                : Text.rich(
                    TextSpan(children: textSpans),
                    textAlign: TextAlign.justify,
                  ),
            if (widget.useReadMoreProp && isExceedsMaxLines && !isExpandedAllTexts)
              Padding(
                padding: EdgeInsets.only(top: AppSizes.xsmallSpace),
                child: InkWell(
                  onTap: _toggleExpand,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        _isExpanded ? AppStrings.of(context).readLess : AppStrings.of(context).readMore,
                        style: normalTextStyle.copyWith(color: readMoreTextColor),
                      ),
                      HorizontalSpace.small(),
                      _isExpanded ? AppIcons.arrowUp(readMoreTextColor) : AppIcons.arrowDown(readMoreTextColor),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _buildSpans({
    required BuildContext context,
    required String rawContent,
    required TextStyle normalTextStyle,
    required TextStyle highlightedTextStyle,
    required List<String> words,
    required bool isArabic,
    required ReadingPreferencesState readingPrefs,
    required double maxWidth,
    required bool showAll,
  }) {
    final colors = context.themeColors;

    // Non-Arabic or uncolored raw search snippet mode
    if (!isArabic) {
      if (words.isEmpty) {
        return [TextSpan(text: rawContent, style: normalTextStyle.copyWith(color: colors.onBackground))];
      }
      return HighlightedTextHelper(
        text: rawContent,
        searchWords: words,
        highlightedTextStyle: highlightedTextStyle,
        normalTextStyle: normalTextStyle.copyWith(color: colors.onBackground),
        maxWidth: maxWidth,
        showAllContent: showAll,
      ).getSpansSentence();
    }

    // Search snippet preview mode (compact window)
    if (words.isNotEmpty && !showAll) {
      final snippetText =
          HadithTextParser.formatText(rawContent, hideSanad: readingPrefs.hideSanad);
      return HighlightedTextHelper(
        text: snippetText,
        searchWords: words,
        highlightedTextStyle: highlightedTextStyle,
        normalTextStyle: normalTextStyle.copyWith(color: colors.onBackground),
        maxWidth: maxWidth,
        showAllContent: false,
      ).getSpansSentence();
    }

    final parsed = HadithTextParser.parseArabic(rawContent);
    final hasNonSanad = parsed.any((s) => s.type != HadithSegmentType.sanad);
    final filtered = (readingPrefs.hideSanad && hasNonSanad)
        ? parsed.where((s) => s.type != HadithSegmentType.sanad).toList()
        : parsed;

    final spans = <TextSpan>[];
    for (int i = 0; i < filtered.length; i++) {
      final seg = filtered[i];
      String segText = seg.text;
      if (i == 0 && readingPrefs.hideSanad) {
        segText = segText.replaceFirst(_leadingPunctTrim, '');
      }
      if (segText.isEmpty) continue;

      final TextStyle segStyle;
      if (!readingPrefs.colorizeHadithText) {
        segStyle = normalTextStyle.copyWith(color: colors.onBackground);
      } else {
        switch (seg.type) {
          case HadithSegmentType.sanad:
            segStyle = normalTextStyle.copyWith(
              color: colors.sanadText,
              fontSize: (normalTextStyle.fontSize ?? 16) * 0.94,
            );
            break;
          case HadithSegmentType.propheticSpeech:
            segStyle = normalTextStyle.copyWith(
              color: colors.propheticText,
              fontWeight: FontWeight.w600,
            );
            break;
          case HadithSegmentType.matn:
            segStyle = normalTextStyle.copyWith(color: colors.onBackground);
            break;
        }
      }

      if (words.isEmpty) {
        spans.add(TextSpan(text: segText, style: segStyle));
      } else {
        spans.addAll(
          HighlightedTextHelper(
            text: segText,
            searchWords: words,
            highlightedTextStyle: highlightedTextStyle,
            normalTextStyle: segStyle,
            maxWidth: maxWidth,
            showAllContent: true,
          ).getSpansSentence(),
        );
      }
    }

    return spans.isEmpty
        ? [TextSpan(text: rawContent, style: normalTextStyle.copyWith(color: colors.onBackground))]
        : spans;
  }

  TextPainter _createTextPainter(
    String content,
    TextStyle textStyle,
    BuildContext context,
    BoxConstraints constraints,
  ) {
    return TextPainter(
      text: TextSpan(text: content, style: textStyle),
      maxLines: widget.maxLinesCount,
      textDirection: context.isArabicLang ? TextDirection.rtl : TextDirection.ltr,
    )..layout(maxWidth: constraints.maxWidth);
  }
}
