import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/src/app_router.dart';
import 'package:hadith_books/src/injection_manager.dart';
import 'package:toastification/toastification.dart';

import '../config/local/l10n.dart';
import '../features/features.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class HadithBooksApp extends StatefulWidget {
  const HadithBooksApp({super.key});

  @override
  State<HadithBooksApp> createState() => _HadithBooksAppState();
}

class _HadithBooksAppState extends State<HadithBooksApp> {
  @override
  void initState() {
    super.initState();
    final di = InjectionManager.instance;
    di.localeCubit.getSavedLocale();
    di.themeCubit.getSavedTheme();
    di.changeFontSizeSliderCubit.getSavedFontSize();
    di.changeHadithFontStyleCubit.getSavedFontStyle();
    di.changeHadithViewTypeCubit.getSavedHadithViewType();
    di.expandAllOptionCubit.getSavedHadithViewType();
    di.sharhCubit.loadDownloadedPackages();
    di.readingPreferencesCubit.loadPreferences();
    di.readingGoalCubit.load();
    di.favoriteCubit.loadFavoriteKeys();
    di.favoriteFoldersCubit.loadFolders();
    di.hadithNotesCubit.loadNotes();
    di.dailyNotificationCubit.loadAndRefresh(
      isArabic: di.localeCubit.state.locale == 'ar',
    );
    di.appInitializationCubit.initializeApp();

    // Wire deep links from Android Home Screen Widget & Daily Notifications
    WidgetsBinding.instance.addPostFrameCallback((_) {
      di.dailyWidgetService.initializeDeepLinkHandler(_openHadithDeepLink);
      di.dailyNotificationService.consumeLaunchPayload(_openHadithDeepLink);
    });
  }

  void _openHadithDeepLink(int bookId, int hadithId) {
    final navCtx = AppConstants.navigatorKey.currentContext;
    if (navCtx == null) return;
    appRouter.pushNamed(
      AppRoutes.hadithsViewPage.name,
      queryParameters: {
        'bookId': '$bookId',
        'hadithId': '$hadithId',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final di = InjectionManager.instance;
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: di.searchCubit),
        BlocProvider.value(value: di.homePageScreensCubit),
        BlocProvider.value(value: di.hadithHomeCubit),
        BlocProvider.value(value: di.favoriteCubit),
        BlocProvider.value(value: di.themeCubit),
        BlocProvider.value(value: di.localeCubit),
        BlocProvider.value(value: di.changeFontSizeSliderCubit),
        BlocProvider.value(value: di.changeHadithFontStyleCubit),
        BlocProvider.value(value: di.changeHadithViewTypeCubit),
        BlocProvider.value(value: di.expandAllOptionCubit),
        BlocProvider.value(value: di.hadithSearchFilterCubit),
        BlocProvider.value(value: di.settingsCubit),
        BlocProvider.value(value: di.sharhCubit),
        BlocProvider.value(value: di.readingPreferencesCubit),
        BlocProvider.value(value: di.readingGoalCubit),
        BlocProvider.value(value: di.favoriteFoldersCubit),
        BlocProvider.value(value: di.hadithNotesCubit),
        BlocProvider.value(value: di.dailyNotificationCubit),
        BlocProvider.value(value: di.topicsCubit),
      ],
      child: _buildChild(),
    );
  }

  Widget _buildChild() {
    return BlocBuilder<LocaleCubit, LocaleState>(
      builder: (context, lcoaleState) => BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) => BlocConsumer<SearchCubit, SearchState>(
          listener: (context, searchState) {
            if (searchState is SearchErrorState) {
              ToatsHelper.error(searchState.message);
            }
          },
          builder: (context, searchState) => _materialWidget(lcoaleState, themeState),
        ),
      ),
    );
  }

  Widget _materialWidget(LocaleState lcoaleState, ThemeState themeState) {
    return ToastificationWrapper(
      child: MaterialApp.router(
        locale: Locale(lcoaleState.locale),
        routerConfig: appRouter,
        localizationsDelegates: const [
          AppStrings.delegate,
          AppLocalizationDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppStrings.delegate.supportedLocales,
        theme: themeState.theme,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => ModernSplashOverlay(
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
