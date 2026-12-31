import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';

import '../../../../config/local/l10n.dart';
import '../../data/models/bottom_navigation_bar_item_model.dart';
import '../home_page_screens/home_page_screens_cubit.dart';

class HomePageBottomNavigationBar extends StatelessWidget {
  const HomePageBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomePageScreensCubit, HomePageScreensState>(
      builder: (context, state) {
        final cubit = context.read<HomePageScreensCubit>();
        return AppBottomNavigationBar(
          currentIndex: cubit.getSelectedScreenIndex,
          onTap: (index) {
            if (index != cubit.getSelectedScreenIndex) {
              HapticFeedback.selectionClick();
            }
            cubit.changeScreen(index);
          },
          items: cubit.getAllScreensModels
              .map((e) => _bottomNavigationBarItem(context, e))
              .toList(growable: false),
        );
      },
    );
  }

  BottomNavigationBarItem _bottomNavigationBarItem(
    BuildContext context,
    BottomNavigationBarItemModel item,
  ) {
    return BottomNavigationBarItem(
      icon: item.icon,
      activeIcon: item.activeIcon ?? item.icon,
      label: AppStrings.of(context).screenTitle(item.screenEnum),
    );
  }
}
