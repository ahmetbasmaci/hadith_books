import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../src/app_router.dart';
import '../../../../src/injection_manager.dart';
import '../../../features.dart';

class TopicHadithsPage extends StatefulWidget {
  const TopicHadithsPage({
    super.key,
    required this.topicId,
  });

  final int topicId;

  @override
  State<TopicHadithsPage> createState() => _TopicHadithsPageState();
}

class _TopicHadithsPageState extends State<TopicHadithsPage> {
  static const int _pageSize = 20;
  final ScrollController _scrollController = ScrollController();
  TopicEntity? _topic;
  final List<TopicHadithEntry> _entries = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitial();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isLoadingMore || !_hasMore) return;
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 320) {
      _loadMore();
    }
  }

  Future<void> _loadInitial() async {
    try {
      final ds = InjectionManager.instance.topicsDataSource;
      final results = await Future.wait([
        ds.getTopicById(widget.topicId),
        ds.getTopicHadiths(widget.topicId, limit: _pageSize, offset: 0),
      ]);
      if (!mounted) return;
      final list = results[1] as List<TopicHadithEntry>;
      setState(() {
        _topic = results[0] as TopicEntity?;
        _entries
          ..clear()
          ..addAll(list);
        _hasMore = list.length >= _pageSize;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    try {
      final list = await InjectionManager.instance.topicsDataSource.getTopicHadiths(
        widget.topicId,
        limit: _pageSize,
        offset: _entries.length,
      );
      if (!mounted) return;
      setState(() {
        _entries.addAll(list);
        _hasMore = list.length >= _pageSize;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final title = _topic?.title(isArabic) ?? TopicsStrings.pageTitle(isArabic);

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_topic != null)
                          Text(
                            TopicsStrings.hadithCountBadge(_topic!.hadithCount, isArabic),
                            style: AppStyles.xSmall.copyWith(color: colors.primary),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _entries.isEmpty
                      ? Center(
                          child: Text(
                            TopicsStrings.emptyState(isArabic),
                            style: AppStyles.normal.copyWith(color: colors.natural),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.only(top: 10, bottom: 28),
                          itemCount: _entries.length + (_isLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= _entries.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            final entry = _entries[index];
                            return Column(
                              children: [
                                HadithCardItem(
                                  index: index,
                                  hadith: entry.hadith,
                                  hadithBookEntity: entry.bookShell,
                                  showBookTitle: true,
                                  isPageView: false,
                                ),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    AppSizes.screenPadding,
                                    0,
                                    AppSizes.screenPadding,
                                    AppSizes.mediumSpace,
                                  ),
                                  child: Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: TextButton.icon(
                                      style: TextButton.styleFrom(
                                        foregroundColor: colors.secondary,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: () => NavigatorHelper.pushNamed(
                                        AppRoutes.hadithsViewPage,
                                        arguments: {
                                          'bookId': '${entry.hadith.bookId}',
                                          'hadithId': '${entry.hadith.id}',
                                        },
                                      ),
                                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                                      label: Text(
                                        TopicsStrings.openInBook(isArabic),
                                        style: AppStyles.xSmall.bold.copyWith(color: colors.secondary),
                                      ),
                                    ),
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
