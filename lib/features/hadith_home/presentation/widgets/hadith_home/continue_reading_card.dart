import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/core.dart';
import '../../../../../src/app_router.dart';
import '../../../../features.dart';

class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return BlocBuilder<ReadingGoalCubit, ReadingGoalState>(
      builder: (context, goalState) {
        final bookEnum = goalState.lastOpenedBook;
        if (bookEnum == null) return const SizedBox.shrink();

        final lastId = context.read<HadithHomeCubit>().getLastReadedHadithId(bookEnum);
        final progress = (lastId / bookEnum.hadithsCount).clamp(0.0, 1.0);

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
          child: Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => NavigatorHelper.pushNamed(
                AppRoutes.hadithsViewPage,
                extra: HadithBooksEnumCodec().encoder.convert(bookEnum),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: colors.secondary.withValues(alpha: isDark ? 0.35 : 0.22),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        bookEnum.bookImage,
                        width: 46,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            HomeStrings.continueReadingTitle(isArabic),
                            style: AppStyles.xSmall.bold.copyWith(color: colors.secondary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            bookEnum.bookName,
                            style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 5,
                                    backgroundColor: colors.natural.withValues(alpha: 0.18),
                                    valueColor: AlwaysStoppedAnimation<Color>(colors.secondary),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                HomeStrings.hadithNumberLabel(lastId, isArabic),
                                style: AppStyles.xSmall.copyWith(color: colors.natural, fontSize: 10.5),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: colors.secondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            HomeStrings.continueReadingAction(isArabic),
                            style: AppStyles.xSmall.bold.copyWith(
                              color: isDark ? const Color(0xFF0A2239) : Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: isDark ? const Color(0xFF0A2239) : Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
