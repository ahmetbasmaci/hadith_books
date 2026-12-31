import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';

import '../../../../src/src.dart';
import '../../../features.dart';
part 'home_page_screens_state.dart';

class HomePageScreensCubit extends Cubit<HomePageScreensState> {
  HomePageScreensCubit() : super(HomePageScreensState(HomePageScreensEnum.home)) {
    _initScreensModels();
  }

  late final List<BottomNavigationBarItemModel> _bottomNavigationBarItemModels;
  bool favoriteOpened = false;

  void _initScreensModels() {
    _bottomNavigationBarItemModels = [
      _getHomeScreenModel(),
      _getFavoriteScreenModel(),
      _getSettingsScreenModel(),
      _getAppDeveloperScreenModel(),
    ];
  }

  BottomNavigationBarItemModel _getHomeScreenModel() {
    return BottomNavigationBarItemModel(
      screenEnum: HomePageScreensEnum.home,
      screen: const HadithHomeBody(),
      icon: const Icon(Icons.home_outlined),
      activeIcon: const Icon(Icons.home_rounded),
    );
  }

  BottomNavigationBarItemModel _getFavoriteScreenModel() {
    return BottomNavigationBarItemModel(
      screenEnum: HomePageScreensEnum.favorite,
      screen: const FavoritePage(),
      icon: const Icon(Icons.favorite_border_rounded),
      activeIcon: const Icon(Icons.favorite_rounded),
      appBarTrailing: const FavoriteSelectZikrType(),
    );
  }

  BottomNavigationBarItemModel _getSettingsScreenModel() {
    return BottomNavigationBarItemModel(
      screenEnum: HomePageScreensEnum.settings,
      screen: const SettingsPage(),
      icon: const Icon(Icons.settings_outlined),
      activeIcon: const Icon(Icons.settings_rounded),
    );
  }

  BottomNavigationBarItemModel _getAppDeveloperScreenModel() {
    return BottomNavigationBarItemModel(
      screenEnum: HomePageScreensEnum.aboutApp,
      screen: BlocProvider(
        create: (context) => InjectionManager.instance.appDeveloperCubit,
        child: const AppDeveloperPage(),
      ),
      icon: const Icon(Icons.support_agent_outlined),
      activeIcon: const Icon(Icons.support_agent_rounded),
    );
  }

  void changeScreen(int index) {
    final selectedScreenEnum =
        HomePageScreensEnum.values.firstWhere((element) => element.index == index);
    if (selectedScreenEnum == HomePageScreensEnum.favorite) {
      favoriteOpened = true;
      unawaited(InjectionManager.instance.favoriteCubit.refreshIfDirty());
    }
    emit(HomePageScreensState(selectedScreenEnum));
  }

  BottomNavigationBarItemModel get getSelectedScreenModel {
    return _bottomNavigationBarItemModels[state.selectedScreen.index];
  }

  List<BottomNavigationBarItemModel> get getAllScreensModels => _bottomNavigationBarItemModels;

  int get getSelectedScreenIndex => state.selectedScreen.index;
}
