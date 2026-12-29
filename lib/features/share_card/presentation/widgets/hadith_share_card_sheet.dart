import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

class HadithShareCardSheet extends StatefulWidget {
  const HadithShareCardSheet({
    super.key,
    required this.hadith,
    required this.bookEntity,
  });

  final HadithEntity hadith;
  final HadithBookEntity bookEntity;

  static Future<void> show(
    BuildContext context, {
    required HadithEntity hadith,
    required HadithBookEntity bookEntity,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.themeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => HadithShareCardSheet(hadith: hadith, bookEntity: bookEntity),
    );
  }

  @override
  State<HadithShareCardSheet> createState() => _HadithShareCardSheetState();
}

class _HadithShareCardSheetState extends State<HadithShareCardSheet> {
  final GlobalKey _repaintKey = GlobalKey();
  HadithCardTemplate _template = HadithCardTemplate.oliveLight;
  HadithCardFormat _format = HadithCardFormat.square;
  late bool _hideSanad;
  late double _fontSize;
  bool _isExporting = false;

  static const double _minFontSize = 12.0;
  static const double _maxFontSize = 32.0;

  @override
  void initState() {
    super.initState();
    _hideSanad = context.read<ReadingPreferencesCubit>().state.hideSanad;
    final len = widget.hadith.arabic.length;
    _fontSize = len > 650
        ? 15.0
        : len > 420
            ? 17.5
            : len > 220
                ? 20.0
                : 22.5;
  }

  void _stepFontSize(double delta) {
    setState(() {
      _fontSize = (_fontSize + delta).clamp(_minFontSize, _maxFontSize);
    });
  }

  Future<void> _exportAndShare(BuildContext buttonContext) async {
    final isArabic = context.isArabicLang;
    setState(() => _isExporting = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('RepaintBoundary unavailable');

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw StateError('Failed to encode PNG');

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/hadith_card_${widget.hadith.bookId}_${widget.hadith.id}_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

      if (!mounted || !buttonContext.mounted) return;
      final caption = AppConstants.appLink.isNotEmpty
          ? '${ShareCardStrings.appWatermark(isArabic)}\n${AppConstants.appLink}'
          : ShareCardStrings.appWatermark(isArabic);
      await ShareHelper.shareImageFile(buttonContext, file.path, text: caption);
    } catch (e) {
      PrinterHelper.printError('Share card export failed: $e');
      if (mounted) {
        ToatsHelper.error(ShareCardStrings.shareCardError(isArabic));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final fontFamily =
        context.watch<ChangeHadithFontStyleCubit>().state.hadithFontStyleEnum.name;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.6,
      builder: (_, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.natural.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    ShareCardStrings.cardEditorTitle(isArabic),
                    style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: RepaintBoundary(
                            key: _repaintKey,
                            child: HadithShareCardCanvas(
                              hadith: widget.hadith,
                              bookEntity: widget.bookEntity,
                              template: _template,
                              format: _format,
                              hideSanad: _hideSanad,
                              fontFamily: fontFamily,
                              fontSize: _fontSize,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Live font size control card
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                      decoration: BoxDecoration(
                        color: colors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colors.natural.withValues(alpha: 0.2),
                          width: 0.8,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(Icons.format_size_rounded, size: 18, color: colors.primary),
                              const SizedBox(width: 8),
                              Text(
                                ShareCardStrings.fontSizeLabel(isArabic),
                                style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${_fontSize.round()} pt',
                                  style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              IconButton(
                                tooltip: ShareCardStrings.decreaseFontTooltip(isArabic),
                                visualDensity: VisualDensity.compact,
                                onPressed: _fontSize > _minFontSize ? () => _stepFontSize(-1) : null,
                                icon: const Icon(Icons.remove_circle_outline_rounded),
                              ),
                              Expanded(
                                child: Slider(
                                  min: _minFontSize,
                                  max: _maxFontSize,
                                  divisions: 20,
                                  value: _fontSize,
                                  label: '${_fontSize.round()} pt',
                                  onChanged: (value) => setState(() => _fontSize = value),
                                ),
                              ),
                              IconButton(
                                tooltip: ShareCardStrings.increaseFontTooltip(isArabic),
                                visualDensity: VisualDensity.compact,
                                onPressed: _fontSize < _maxFontSize ? () => _stepFontSize(1) : null,
                                icon: const Icon(Icons.add_circle_outline_rounded),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Template swatches
                    SizedBox(
                      height: 46,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: HadithCardTemplate.all.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final tpl = HadithCardTemplate.all[i];
                          final selected = tpl.id == _template.id;
                          return ChoiceChip(
                            avatar: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: tpl.backgroundGradient),
                                border: Border.all(color: tpl.frameBorder, width: 1.5),
                              ),
                            ),
                            label: Text(
                              tpl.nameBuilder(isArabic),
                              style: AppStyles.xSmall.bold.copyWith(
                                color: selected ? colors.primary : colors.onBackground,
                              ),
                            ),
                            selected: selected,
                            showCheckmark: false,
                            selectedColor: colors.primary.withValues(alpha: 0.14),
                            onSelected: (_) => setState(() => _template = tpl),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Format selector + Hide Sanad
                    Row(
                      children: [
                        ChoiceChip(
                          label: Text(
                            ShareCardStrings.formatSquare(isArabic),
                            style: AppStyles.xSmall.bold,
                          ),
                          selected: _format == HadithCardFormat.square,
                          onSelected: (_) => setState(() => _format = HadithCardFormat.square),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(
                            ShareCardStrings.formatStory(isArabic),
                            style: AppStyles.xSmall.bold,
                          ),
                          selected: _format == HadithCardFormat.story,
                          onSelected: (_) => setState(() => _format = HadithCardFormat.story),
                        ),
                      ],
                    ),
                    if (isArabic)
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          ShareCardStrings.hideSanadToggle(isArabic),
                          style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                        ),
                        value: _hideSanad,
                        onChanged: (v) => setState(() => _hideSanad = v),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: Builder(
                  builder: (btnCtx) => SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isExporting ? null : () => _exportAndShare(btnCtx),
                      icon: _isExporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.share_rounded, size: 20),
                      label: Text(
                        _isExporting
                            ? ShareCardStrings.generatingCard(isArabic)
                            : ShareCardStrings.shareCardButton(isArabic),
                        style: AppStyles.normal.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
