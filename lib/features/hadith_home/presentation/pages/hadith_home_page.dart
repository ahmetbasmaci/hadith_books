import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/features/hadith_home/presentation/home_page_screens/home_page_screens_cubit.dart';
import '../widgets/home_page_bottom_navigation_bar.dart';
import '../widgets/home_page_appbar_list_tile.dart';

class HadithHomePage extends StatefulWidget {
  const HadithHomePage({super.key});

  @override
  State<HadithHomePage> createState() => _HadithHomePageState();
}

class _HadithHomePageState extends State<HadithHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: BlocBuilder<HomePageScreensCubit, HomePageScreensState>(
                builder: (context, state) {
                  return const HomePageAppbarListTile(showBackIcon: false);
                },
              ),
            ),
            _bodyContainer(context),
          ],
        ),
      ),
      bottomNavigationBar: const HomePageBottomNavigationBar(),
    );
  }

  Positioned _bodyContainer(BuildContext context) {
    final appBarHeight = AppSizes.appbarH(context).clamp(56.0, 72.0);
    return Positioned.fill(
      top: appBarHeight,
      child: Container(
        decoration: BoxDecoration(
          color: context.themeColors.background,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppSizes.borderRadius),
            topRight: Radius.circular(AppSizes.borderRadius),
          ),
        ),
        child: BlocBuilder<HomePageScreensCubit, HomePageScreensState>(
          builder: (context, state) {
            final cubit = context.read<HomePageScreensCubit>();
            return IndexedStack(
              index: state.selectedScreen.index,
              children: cubit.getAllScreensModels.map((m) => m.screen).toList(growable: false),
            );
          },
        ),
      ),
    );
  }
}
