import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/config/local/l10n.dart';
import 'package:hadith_books/src/app_router.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

class AutherPage extends StatefulWidget {
  const AutherPage({super.key, required this.hadithBooksEnum});

  final HadithBooksEnum hadithBooksEnum;

  @override
  State<AutherPage> createState() => _AutherPageState();
}

class _AutherPageState extends State<AutherPage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController(initialPage: 0);
  late final Future<HadithBookFullModel> _overviewFuture;

  @override
  void initState() {
    super.initState();
    _overviewFuture = context.read<HadithHomeCubit>().getBookOverview(widget.hadithBooksEnum);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HadithBookFullModel>(
      future: _overviewFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
          return const AppWaitScreen();
        }
        return _buildBody(snapshot.data!);
      },
    );
  }

  Widget _buildBody(HadithBookFullModel model) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;
    final meta = model.hadithBook.metadata;
    final chaptersCount = model.hadithBook.chapters.length;
    final auther = model.auther;
    final bookTitle = meta.localizedName(isArabic);
    final imamName = auther.localizedName(isArabic);
    final lastReadId = context.read<HadithHomeCubit>().getLastReadedHadithId(widget.hadithBooksEnum);
    final gradingRef = GradingMethodologyConfig.forBook(widget.hadithBooksEnum.bookId);
    final neutral = colors.onBackground.withValues(alpha: 0.72);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Clean top header bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(color: colors.natural.withValues(alpha: 0.14), width: 0.7),
                ),
              ),
              child: Row(
                children: [
                  const AppBackBtn(),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      bookTitle,
                      style: AppStyles.normal.bold.copyWith(color: colors.onBackground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: ReadingStrings.shareBookInfoTooltip(isArabic),
                    icon: Icon(Icons.share_outlined, size: 21, color: neutral),
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    onPressed: () {
                      final shareText =
                          '$bookTitle\n$imamName\n\n${meta.localizedDescription(isArabic)}';
                      ShareHelper.shareText(context, shareText);
                    },
                  ),
                ],
              ),
            ),

            // Editorial Hero Identity Card
            Container(
              color: colors.surface,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 70,
                        height: 96,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: colors.natural.withValues(alpha: 0.16),
                            width: 0.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Image.asset(
                            widget.hadithBooksEnum.bookImage,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bookTitle,
                              style: AppStyles.titleSmall.bold.copyWith(
                                color: colors.onBackground,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (imamName.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                imamName,
                                style: AppStyles.small.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _MetaChip(
                                  label: HomeStrings.chaptersShort(chaptersCount, isArabic),
                                ),
                                _MetaChip(
                                  label: HomeStrings.hadithsShort(meta.length, isArabic),
                                ),
                                if (auther.birthDateHijri > 0 && auther.deathDateHijri > 0)
                                  _MetaChip(
                                    label: ReadingStrings.lifespanHijri(
                                      auther.birthDateHijri,
                                      auther.deathDateHijri,
                                      isArabic,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Sleek Segmented Tab Switcher (replaces redundant bottom nav bar)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
                        width: 0.7,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SegmentButton(
                            selected: _currentIndex == 0,
                            icon: Icons.menu_book_outlined,
                            label: AppStrings.of(context).bookInfo,
                            onTap: () => _selectTab(0),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _SegmentButton(
                            selected: _currentIndex == 1,
                            icon: Icons.person_outline_rounded,
                            label: AppStrings.of(context).imamInfo,
                            onTap: () => _selectTab(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              thickness: 0.7,
              color: colors.natural.withValues(alpha: 0.14),
            ),

            // Scrollable editorial content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (idx) => setState(() => _currentIndex = idx),
                children: [
                  AutherBody(
                    sectionTitle: ReadingStrings.aboutBookSection(isArabic),
                    content: meta.localizedDescription(isArabic),
                    bottomCard: gradingRef == null
                        ? null
                        : _GradingSummaryCard(gradingRef: gradingRef),
                  ),
                  AutherBody(
                    sectionTitle: ReadingStrings.imamBioSection(isArabic),
                    content: auther.localizedBio(isArabic),
                    topCard: (auther.birthDateHijri > 0 && auther.deathDateHijri > 0)
                        ? _ImamTimelineStrip(
                            birth: auther.birthDateHijri,
                            death: auther.deathDateHijri,
                          )
                        : null,
                  ),
                ],
              ),
            ),

            // Pinned bottom CTA bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(color: colors.natural.withValues(alpha: 0.14), width: 0.7),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => NavigatorHelper.pushNamed(
                    AppRoutes.hadithsViewPage,
                    arguments: {'bookId': '${widget.hadithBooksEnum.bookId}'},
                  ),
                  icon: const Icon(Icons.menu_book_rounded, size: 19, color: Colors.white),
                  label: Text(
                    lastReadId > 0
                        ? ReadingStrings.continueBookAction(lastReadId, isArabic)
                        : ReadingStrings.openBookAction(isArabic),
                    style: AppStyles.small.bold.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colors.natural.withValues(alpha: isDark ? 0.24 : 0.18),
          width: 0.7,
        ),
      ),
      child: Text(
        label,
        style: AppStyles.xSmall.bold.copyWith(
          color: colors.onBackground.withValues(alpha: 0.8),
          fontSize: 11,
          height: 1.2,
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final fg = selected ? Colors.white : colors.onBackground.withValues(alpha: 0.75);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 38,
          decoration: BoxDecoration(
            color: selected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppStyles.xSmall.bold.copyWith(color: fg, height: 1.2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImamTimelineStrip extends StatelessWidget {
  const _ImamTimelineStrip({
    required this.birth,
    required this.death,
  });

  final int birth;
  final int death;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;
    final age = (death - birth).clamp(0, 200);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.natural.withValues(alpha: isDark ? 0.2 : 0.14),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatCell(
              label: ReadingStrings.birthLabel(isArabic),
              value: ReadingStrings.hijriYearValue(birth, isArabic),
            ),
          ),
          Container(width: 0.8, height: 32, color: colors.natural.withValues(alpha: 0.2)),
          Expanded(
            child: _StatCell(
              label: ReadingStrings.deathLabel(isArabic),
              value: ReadingStrings.hijriYearValue(death, isArabic),
            ),
          ),
          Container(width: 0.8, height: 32, color: colors.natural.withValues(alpha: 0.2)),
          Expanded(
            child: _StatCell(
              label: ReadingStrings.ageLabel(isArabic),
              value: ReadingStrings.ageYearsValue(age, isArabic),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppStyles.xSmall.copyWith(color: colors.natural, fontSize: 11),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _GradingSummaryCard extends StatelessWidget {
  const _GradingSummaryCard({required this.gradingRef});

  final BookGradingReference gradingRef;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.natural.withValues(alpha: isDark ? 0.2 : 0.14),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 17, color: colors.primary),
              const SizedBox(width: 8),
              Text(
                ReadingStrings.gradingSummarySection(isArabic),
                style: AppStyles.small.bold.copyWith(color: colors.onBackground),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            gradingRef.coverageNote(isArabic),
            style: AppStyles.xSmall.copyWith(
              color: colors.onBackground.withValues(alpha: 0.82),
              height: 1.55,
            ),
          ),
          if (gradingRef.scholars.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final scholar in gradingRef.scholars)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '• ${scholar.scholarName(isArabic)} — ${scholar.referenceBook(isArabic)}',
                  style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.45),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
