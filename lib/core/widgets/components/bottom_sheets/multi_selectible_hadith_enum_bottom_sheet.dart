import 'package:flutter/material.dart';
import '../../../../config/local/l10n.dart';
import '../../../core.dart';

class MultiSelectibleHadithEnumBottomSheet {
  final BuildContext context;
  final String title;
  final List<HadithBooksEnum> selectedItems;

  MultiSelectibleHadithEnumBottomSheet({
    required this.context,
    required this.title,
    required List<HadithBooksEnum> selectedItems,
  }) : selectedItems = List<HadithBooksEnum>.from(selectedItems);

  bool _isConfermSelected = false;
  int get selectedItemsCount => selectedItems.length;
  bool get isAllItemsSelected => selectedItems.length == HadithBooksEnum.values.length;

  Future<(bool isConfermSelected, List<HadithBooksEnum> selectedItems)> show() async {
    await showModalBottomSheet(
      context: AppConstants.context,
      shape: RoundedRectangleBorder(borderRadius: _borderRadius()),
      backgroundColor: AppConstants.context.themeColors.background,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppSizes.smallSpace),
            child: _MultiSelectSheetBody(
              title: title,
              selectedItems: selectedItems,
              onConfirm: () {
                if (selectedItemsCount == 0) {
                  ToatsHelper.error(AppStrings.of(context).pleaseSelectAtLeastOneBook);
                  return;
                }
                _isConfermSelected = true;
                NavigatorHelper.pop();
              },
              onCancel: () {
                _isConfermSelected = false;
                NavigatorHelper.pop();
              },
            ),
          ),
        );
      },
    );
    return (_isConfermSelected, selectedItems);
  }

  BorderRadius _borderRadius() {
    return BorderRadius.only(
      topLeft: Radius.circular(AppSizes.borderRadius),
      topRight: Radius.circular(AppSizes.borderRadius),
    );
  }
}

class _MultiSelectSheetBody extends StatefulWidget {
  const _MultiSelectSheetBody({
    required this.title,
    required this.selectedItems,
    required this.onConfirm,
    required this.onCancel,
  });

  final String title;
  final List<HadithBooksEnum> selectedItems;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  State<_MultiSelectSheetBody> createState() => _MultiSelectSheetBodyState();
}

class _MultiSelectSheetBodyState extends State<_MultiSelectSheetBody> {
  final ScrollController _scrollController = ScrollController();

  bool get _isAllSelected => widget.selectedItems.length == HadithBooksEnum.values.length;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _triggerSelectAll() {
    setState(() {
      if (_isAllSelected) {
        widget.selectedItems.clear();
      } else {
        widget.selectedItems
          ..clear()
          ..addAll(HadithBooksEnum.values);
      }
    });
  }

  void _toggleItem(HadithBooksEnum item) {
    setState(() {
      if (widget.selectedItems.contains(item)) {
        widget.selectedItems.remove(item);
      } else {
        widget.selectedItems.add(item);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final total = HadithBooksEnum.values.length;

    return Column(
      children: [
        BottomSheetSelectionTitle(title: widget.title),
        Row(
          children: [
            TextButton.icon(
              onPressed: _triggerSelectAll,
              icon: AppIcons.animatedCheck3State(
                _isAllSelected,
                widget.selectedItems.isNotEmpty,
                color: colors.primary,
              ),
              label: Text(
                AppStrings.of(context).selectAll,
                style: AppStyles.small.bold.copyWith(color: colors.onBackground),
              ),
            ),
            Text(
              context.isArabicLang
                  ? '${widget.selectedItems.length} / $total'
                  : '${widget.selectedItems.length}/$total',
              style: AppStyles.small.bold.copyWith(color: colors.natural),
            ),
            const Spacer(),
            TextButton(
              onPressed: widget.onCancel,
              child: Text(AppStrings.of(context).close),
            ),
            HorizontalSpace.small(),
            ElevatedButton(
              onPressed: widget.onConfirm,
              child: Text(
                AppStrings.of(context).confirm,
                style: AppStyles.small.bold,
              ),
            ),
          ],
        ),
        const Divider(),
        Expanded(
          child: AppScrollbar(
            controller: _scrollController,
            child: AnimationGridUpToDownParent(
              child: GridView.builder(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.smallScreenPadding,
                  vertical: AppSizes.xsmallSpace,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSizes.smallSpace,
                  mainAxisSpacing: AppSizes.smallSpace,
                  childAspectRatio: 2.8,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: HadithBooksEnum.values.length,
                itemBuilder: (context, index) {
                  final item = HadithBooksEnum.values[index];
                  final isSelected = widget.selectedItems.contains(item);
                  return AnimationGridUpToDown(
                    index: index,
                    columnCount: 2,
                    child: Material(
                      color: isSelected ? colors.primary.withValues(alpha: context.isDark ? 0.2 : 0.12) : colors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _toggleItem(item),
                        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: AppSizes.smallSpace),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                            border: Border.all(
                              color: isSelected ? colors.primary : colors.natural.withValues(alpha: 0.3),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              AppIcons.animatedCheck(isSelected, color: colors.primary),
                              HorizontalSpace.small(),
                              Expanded(
                                child: Text(
                                  item.bookName,
                                  style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
