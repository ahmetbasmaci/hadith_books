import 'package:flutter/material.dart';
import 'package:hadith_books/core/core.dart';

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
    this.onTap,
    required this.items,
  });

  final int currentIndex;
  final Function(int)? onTap;
  final List<BottomNavigationBarItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.natural.withValues(alpha: 0.16),
            width: 0.7,
          ),
        ),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: colors.surface,
        elevation: 0,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.natural,
        showUnselectedLabels: true,
        selectedLabelStyle: AppStyles.xSmall.bold,
        unselectedLabelStyle: AppStyles.xSmall,
        currentIndex: currentIndex,
        onTap: onTap,
        items: items,
        iconSize: 22,
      ),
    );
  }
}
