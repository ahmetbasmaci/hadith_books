import 'package:flutter/material.dart';

import '../../../../../core/core.dart';
import '../../../../../src/app_router.dart';
import '../../../../../src/injection_manager.dart';
import '../../../../features.dart';

class DailyHadithCard extends StatefulWidget {
  const DailyHadithCard({super.key});

  @override
  State<DailyHadithCard> createState() => _DailyHadithCardState();
}

class _DailyHadithCardState extends State<DailyHadithCard> {
  int _cycleOffset = 0;
  Future<DailyHadithEntry?>? _entryFuture;

  @override
  void initState() {
    super.initState();
    _loadEntry(syncWidget: true);
  }

  void _loadEntry({bool syncWidget = false}) {
    final future = InjectionManager.instance.dailyHadithService.getTodayHadith(
      cycleOffset: _cycleOffset,
    );
    _entryFuture = future;
    if (syncWidget) {
      future.then((entry) {
        if (entry != null) {
          InjectionManager.instance.dailyWidgetService.syncTodayHadith(entry);
        }
      });
    }
  }

  void _nextHadith() {
    setState(() {
      _cycleOffset++;
      _loadEntry();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
      child: FutureBuilder<DailyHadithEntry?>(
        future: _entryFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data == null) {
            return const SizedBox.shrink();
          }
          final entry = snapshot.data!;
          final displayBody = isArabic
              ? HadithTextParser.formatText(entry.hadith.arabic, hideSanad: true)
              : (entry.hadith.english.text.isNotEmpty
                  ? entry.hadith.english.text
                  : entry.hadith.arabic);

          return Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colors.primary.withValues(alpha: isDark ? 0.35 : 0.22),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 4,
                  color: colors.primary,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: isDark ? 0.22 : 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.auto_awesome_rounded, size: 13, color: colors.primary),
                                const SizedBox(width: 5),
                                Text(
                                  HomeStrings.dailyHadithTitle(isArabic),
                                  style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              HadithLocalizationHelper.getBookName(entry.bookEntity),
                              style: AppStyles.xSmall.copyWith(color: colors.natural),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          HadithGradeBadge(
                            bookId: entry.hadith.bookId,
                            hadithId: entry.hadith.id,
                            arabicText: entry.hadith.arabic,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        displayBody,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.justify,
                        style: AppStyles.hadithContentFontStyle.copyWith(
                          color: colors.onBackground,
                          fontSize: (AppStyles.hadithContentFontStyle.fontSize ?? 17).clamp(14.0, 20.0),
                          height: isArabic ? 1.85 : 1.55,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colors.primary,
                                side: BorderSide(color: colors.primary.withValues(alpha: 0.4)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              onPressed: () => NavigatorHelper.pushNamed(
                                AppRoutes.searchedHadithViewPage,
                                extra: {
                                  'hadith': entry.hadith.toJson(),
                                  'searchText': '',
                                },
                              ),
                              icon: const Icon(Icons.menu_book_rounded, size: 17),
                              label: Text(
                                HomeStrings.dailyHadithOpen(isArabic),
                                style: AppStyles.xSmall.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              onPressed: () => HadithShareCardSheet.show(
                                context,
                                hadith: entry.hadith,
                                bookEntity: entry.bookEntity,
                              ),
                              icon: const Icon(Icons.image_outlined, size: 17),
                              label: Text(
                                HomeStrings.dailyHadithShareCard(isArabic),
                                style: AppStyles.xSmall.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: HomeStrings.dailyHadithAnother(isArabic),
                            onPressed: _nextHadith,
                            icon: Icon(Icons.refresh_rounded, color: colors.secondary, size: 22),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
