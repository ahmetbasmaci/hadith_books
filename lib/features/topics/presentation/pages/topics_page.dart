import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../../src/app_router.dart';
import '../cubit/topics_cubit.dart';
import '../../domain/entities/topic_entity.dart';

IconData topicIconForKey(String key) {
  switch (key) {
    case 'sparkles':
      return Icons.auto_awesome_rounded;
    case 'mosque':
      return Icons.mosque_rounded;
    case 'favorite':
      return Icons.favorite_rounded;
    case 'menu_book':
      return Icons.menu_book_rounded;
    case 'family_restroom':
      return Icons.family_restroom_rounded;
    case 'volunteer_activism':
      return Icons.volunteer_activism_rounded;
    case 'self_improvement':
      return Icons.self_improvement_rounded;
    case 'card_giftcard':
      return Icons.card_giftcard_rounded;
    case 'nights_stay':
      return Icons.nights_stay_rounded;
    case 'home':
      return Icons.home_rounded;
    case 'balance':
      return Icons.balance_rounded;
    case 'wb_sunny':
      return Icons.wb_sunny_rounded;
    default:
      return Icons.auto_stories_rounded;
  }
}

class TopicsPage extends StatefulWidget {
  const TopicsPage({super.key});

  @override
  State<TopicsPage> createState() => _TopicsPageState();
}

class _TopicsPageState extends State<TopicsPage> {
  @override
  void initState() {
    super.initState();
    context.read<TopicsCubit>().loadTopics();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;
    final isWide = ResponsiveManager.isTablet(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.xsmallSpace,
                vertical: AppSizes.smallSpace,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(color: colors.natural.withValues(alpha: 0.16), width: 0.7),
                ),
              ),
              child: Row(
                children: [
                  const AppBackBtn(),
                  SizedBox(width: AppSizes.xsmallSpace),
                  Expanded(
                    child: Text(
                      TopicsStrings.pageTitle(isArabic),
                      style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<TopicsCubit, TopicsState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.errorMessage != null) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSizes.largeSpace),
                        child: Text(
                          TopicsStrings.loadError(isArabic),
                          style: AppStyles.normal.copyWith(color: colors.natural),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  return ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.mediumSpace,
                      AppSizes.screenPadding,
                      AppSizes.xxLargeSpace,
                    ),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: isDark ? 0.32 : 0.22),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: colors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colors.natural.withValues(alpha: isDark ? 0.24 : 0.18),
                                  width: 0.7,
                                ),
                              ),
                              child: Icon(Icons.account_tree_outlined, color: colors.primary, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    TopicsStrings.pageBannerTitle(isArabic),
                                    style: AppStyles.normal.bold.copyWith(color: colors.onBackground),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    TopicsStrings.pageBannerSubtitle(isArabic),
                                    style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.45),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.topics.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isWide ? 3 : 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: isWide ? 1.25 : 1.08,
                        ),
                        itemBuilder: (context, index) => _TopicGridCard(
                          topic: state.topics[index],
                          isArabic: isArabic,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicGridCard extends StatelessWidget {
  const _TopicGridCard({
    required this.topic,
    required this.isArabic,
  });

  final TopicEntity topic;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => NavigatorHelper.pushNamed(
          AppRoutes.topicHadithsPage,
          arguments: {'topicId': '${topic.id}'},
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.14),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                    child: Icon(topicIconForKey(topic.icon), color: colors.primary, size: 21),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
                        width: 0.7,
                      ),
                    ),
                    child: Text(
                      '${topic.hadithCount}',
                      style: AppStyles.xSmall.bold.copyWith(color: colors.primary, fontSize: 10.5),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                topic.title(isArabic),
                style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                topic.subtitle(isArabic),
                style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.3),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
