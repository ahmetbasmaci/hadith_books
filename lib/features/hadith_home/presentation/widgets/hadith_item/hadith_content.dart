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
  const HadithContent({
    super.key,
    required this.content,
    required this.searchText,
    this.highlightTerms,
    required this.useReadMoreProp,
    required this.useSelectible,
    required this.isPageView,
    this.maxLinesCount = 5,
  });

  @override
  HadithContentState createState() => HadithContentState();
}

class HadithContentState extends State<HadithContent> {
  static final RegExp multipleSpacesRegex = RegExp(r'\s{2,}');
  bool _isExpanded = false;
  late String processedContent;

  @override
  void initState() {
    super.initState();
  }

  void _toggleExpand() {
    processedContent = _processContent(widget.content);
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  String _processContent(String content) {
    return content.replaceAll(multipleSpacesRegex, ' ');
  }

  @override
  Widget build(BuildContext context) {
    processedContent = widget.content;
    return LayoutBuilder(
      builder: (context, constraints) {
        final normalTextStyle = AppStyles.hadithContentFontStyle;

        return BlocBuilder<ExpandAllOptionCubit, ExpandAllOptionState>(
          builder: (context, state) {
            return _contentTextWidget(
              context: context,
              content: processedContent,
              constraints: constraints,
              normalTextStyle: normalTextStyle,
              searchWords: widget.searchText.split(' '),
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
    required List<String> searchWords,
  }) {
    final bool isExpandedAllTexts = context.read<ExpandAllOptionCubit>().state.isTextsExpanded;
    final bool needsLineCheck = widget.useReadMoreProp && !_isExpanded && !isExpandedAllTexts && !widget.isPageView;
    bool isExceedsMaxLines = false;

    if (needsLineCheck) {
      final textPainter = _createTextPainter(content, normalTextStyle, context, constraints);
      isExceedsMaxLines = textPainter.didExceedMaxLines;
    } else if (widget.useReadMoreProp && (_isExpanded || isExpandedAllTexts)) {
      isExceedsMaxLines = true;
    }

    final highlightedTextStyle = normalTextStyle.copyWith(
      backgroundColor: context.themeColors.success.withValues(alpha: context.isDark ? 0.35 : 0.25),
      color: context.themeColors.onBackground,
      fontWeight: FontWeight.w700,
    );

    final effectiveTerms = widget.highlightTerms != null && widget.highlightTerms!.isNotEmpty
        ? widget.highlightTerms!
        : searchWords;
    final words = effectiveTerms.where((e) => e.trim().isNotEmpty).toList();

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: DefaultTextStyle(
        textAlign: TextAlign.justify,
        style: normalTextStyle.copyWith(color: context.themeColors.onBackground),
        child: _textWidget(
          normalTextStyle,
          words,
          highlightedTextStyle,
          isExceedsMaxLines,
          constraints.maxWidth,
          context,
        ),
      ),
    );
  }

  Widget _textWidget(
    TextStyle normalTextStyle,
    List<String> words,
    TextStyle highlightedTextStyle,
    bool isExceedsMaxLines,
    double maxWidth,
    BuildContext context,
  ) {
    final bool isExpandedAllTexts = context.read<ExpandAllOptionCubit>().state.isTextsExpanded;
    final bool showAll = _isExpanded || isExpandedAllTexts || widget.isPageView;
    final List<TextSpan> textSpans;

    if (words.isEmpty) {
      textSpans = [TextSpan(text: widget.content, style: normalTextStyle)];
    } else {
      final highlightedTextHelper = HighlightedTextHelper(
        text: widget.content,
        searchWords: words,
        highlightedTextStyle: highlightedTextStyle,
        normalTextStyle: normalTextStyle,
        maxWidth: maxWidth,
        showAllContent: showAll,
      );
      textSpans = highlightedTextHelper.getSpansSentence();
    }

    final readMoreTextColor =
        _isExpanded || isExpandedAllTexts ? context.themeColors.error : context.themeColors.secondary;

    return Column(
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
    );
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
