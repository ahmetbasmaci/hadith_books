import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/config/local/l10n.dart';

import '../../../../../core/core.dart';
import '../../../../../src/injection_manager.dart';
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
    this.searchText = '',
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
  static final RegExp _wordSplitRegex = RegExp(r'(\s+)');

  final List<TapGestureRecognizer> _recognizers = [];
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    final gharib = InjectionManager.instance.gharibHadithService;
    if (!gharib.isLoaded) {
      unawaited(gharib.ensureLoaded());
    }
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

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
                return ValueListenableBuilder<bool>(
                  valueListenable: InjectionManager.instance.gharibHadithService.loadedListenable,
                  builder: (context, _, __) {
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
    final matchedGharib = <GharibWordEntry>[];
    final seenGharib = <String>{};

    _disposeRecognizers();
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
      matchedGharib: matchedGharib,
      seenGharib: seenGharib,
    );

    final readMoreTextColor =
        _isExpanded || isExpandedAllTexts ? context.themeColors.error : context.themeColors.secondary;

    final richText = Text.rich(
      TextSpan(children: textSpans),
      textAlign: TextAlign.justify,
      maxLines: widget.useReadMoreProp ? (showAll ? null : widget.maxLinesCount) : null,
      overflow: widget.useReadMoreProp && !showAll ? TextOverflow.ellipsis : TextOverflow.visible,
    );

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      child: DefaultTextStyle(
        textAlign: TextAlign.justify,
        style: normalTextStyle.copyWith(color: context.themeColors.onBackground),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SelectionArea preserves native long-press selection WITHOUT swallowing TapGestureRecognizer taps.
            widget.useSelectible ? SelectionArea(child: richText) : richText,
            if (widget.isPageView &&
                isArabic &&
                words.isEmpty &&
                readingPrefs.showGharibHighlights &&
                matchedGharib.isNotEmpty)
              _GharibChipsStrip(entries: matchedGharib),
            if (widget.useReadMoreProp && isExceedsMaxLines && !isExpandedAllTexts)
              Padding(
                padding: EdgeInsets.only(top: AppSizes.xsmallSpace),
                child: InkWell(
                  onTap: _toggleExpand,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          _isExpanded ? AppStrings.of(context).readLess : AppStrings.of(context).readMore,
                          style: AppStyles.small.bold.copyWith(color: readMoreTextColor),
                        ),
                        HorizontalSpace.small(),
                        _isExpanded ? AppIcons.arrowUp(readMoreTextColor) : AppIcons.arrowDown(readMoreTextColor),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _buildGharibSpans({
    required BuildContext context,
    required String segText,
    required TextStyle segStyle,
    required List<GharibWordEntry> matchedGharib,
    required Set<String> seenGharib,
  }) {
    final gharibService = InjectionManager.instance.gharibHadithService;
    if (!gharibService.isLoaded) {
      return [TextSpan(text: segText, style: segStyle)];
    }

    final colors = context.themeColors;
    final parts = segText.split(_wordSplitRegex);
    final matches = _wordSplitRegex.allMatches(segText).toList(growable: false);
    final spans = <TextSpan>[];
    final buf = StringBuffer();

    void flushPlain() {
      if (buf.isNotEmpty) {
        spans.add(TextSpan(text: buf.toString(), style: segStyle));
        buf.clear();
      }
    }

    for (int i = 0; i < parts.length; i++) {
      final token = parts[i];
      final entry = token.length >= 3 ? gharibService.lookupWord(token) : null;
      if (entry != null) {
        flushPlain();
        if (seenGharib.add(entry.wordNorm)) {
          matchedGharib.add(entry);
        }
        final recognizer = TapGestureRecognizer()
          ..onTap = () => GharibWordSheet.show(context, entry);
        _recognizers.add(recognizer);
        spans.add(
          TextSpan(
            text: token,
            style: segStyle.copyWith(
              backgroundColor: colors.secondary.withValues(alpha: context.isDark ? 0.22 : 0.14),
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: colors.secondary,
              decorationThickness: 1.8,
            ),
            recognizer: recognizer,
          ),
        );
      } else {
        buf.write(token);
      }

      if (i < matches.length) {
        buf.write(matches[i].group(0)!);
      }
    }

    flushPlain();
    return spans.isEmpty ? [TextSpan(text: segText, style: segStyle)] : spans;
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
    required List<GharibWordEntry> matchedGharib,
    required Set<String> seenGharib,
  }) {
    final colors = context.themeColors;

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

    final enableGharib = words.isEmpty && readingPrefs.showGharibHighlights;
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
        if (enableGharib && seg.type != HadithSegmentType.sanad) {
          spans.addAll(
            _buildGharibSpans(
              context: context,
              segText: segText,
              segStyle: segStyle,
              matchedGharib: matchedGharib,
              seenGharib: seenGharib,
            ),
          );
        } else {
          spans.add(TextSpan(text: segText, style: segStyle));
        }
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

class _GharibChipsStrip extends StatelessWidget {
  const _GharibChipsStrip({required this.entries});

  final List<GharibWordEntry> entries;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 14, color: colors.secondary),
              const SizedBox(width: 5),
              Text(
                '${GharibStrings.wordsInHadithLabel(isArabic)} • ${GharibStrings.tapHint(isArabic)}',
                style: AppStyles.xSmall.copyWith(
                  color: colors.natural,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final entry in entries)
                Material(
                  color: colors.secondary.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(999),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => GharibWordSheet.show(context, entry),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: colors.secondary.withValues(alpha: isDark ? 0.35 : 0.28),
                          width: 0.75,
                        ),
                      ),
                      child: Text(
                        entry.displayWord,
                        style: AppStyles.xSmall.bold.copyWith(
                          color: colors.secondary,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
