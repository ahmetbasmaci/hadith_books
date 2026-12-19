import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hadith_books/src/src.dart';

import '../core/core.dart';
import '../features/features.dart';

enum AppRoutes {
  root("/splash"),
  splash("/splash"),
  onBoard("/onBoard"),

  // Home
  homeHadith("/homeHadith"),
  hadithsViewPage("/hadithsViewPage"),
  settingsPage("/settingsPage"),
  favoritepage("/favoritepage"),
  appDeveloperPage("/appDeveloperPage"),
  autherPage("/autherPage"),
  searchedHadithViewPage("/searchedHadithViewPage"),
  sharhManagerPage("/sharhManagerPage"),
  ;

  const AppRoutes(this.path);
  final String path;
}

GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.homeHadith.path,
  navigatorKey: AppConstants.navigatorKey,
  debugLogDiagnostics: kDebugMode,
  routes: [
    GoRoute(
      path: AppRoutes.onBoard.path,
      name: AppRoutes.onBoard.name,
      builder: (context, state) => BlocProvider(
        create: (context) => InjectionManager.instance.onBoardCubit,
        child: const OnBoardPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.splash.path,
      name: AppRoutes.splash.name,
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => InjectionManager.instance.appInitializationCubit),
          BlocProvider(create: (context) => InjectionManager.instance.splashCubit),
        ],
        child: SplashPage(),
        // child: const SplashPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.homeHadith.path,
      name: AppRoutes.homeHadith.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.scaleTransation(child: const HadithHomePage());
      },
    ),
    GoRoute(
      path: AppRoutes.hadithsViewPage.path,
      name: AppRoutes.hadithsViewPage.name,
      builder: (context, state) {
        var hadithBooksEnum = HadithBooksEnumCodec().decoder.convert(state.extra as String);
        return BlocProvider(
          create: (context) => InjectionManager.instance.hadithViewCubit..init(hadithBooksEnum),
          child: HadithsViewPage(hadithBooksEnum: hadithBooksEnum),
        );
      },
      // pageBuilder: (context, state) {
      //   var hadithBooksEnum = HadithBooksEnumCodec().decoder.convert(state.extra as String);

      //   return PageRouteWithTransition.slideTTDTransation(
      //     child: BlocProvider(
      //       create: (context) => InjectionManager.instance.hadithViewCubit,
      //       child: HadithsViewPage(hadithBooksEnum: hadithBooksEnum),
      //     ),
      //   );
      // },
    ),
    GoRoute(
      path: AppRoutes.settingsPage.path,
      name: AppRoutes.settingsPage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(child: const SettingsPage());
      },
    ),
    GoRoute(
      path: AppRoutes.favoritepage.path,
      name: AppRoutes.favoritepage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(
          child: BlocProvider(
            create: (context) => InjectionManager.instance.favoriteCubit,
            child: const FavoritePage(),
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.appDeveloperPage.path,
      name: AppRoutes.appDeveloperPage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(
          child: BlocProvider(
            create: (context) => InjectionManager.instance.appDeveloperCubit,
            child: const AppDeveloperPage(),
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.autherPage.path,
      name: AppRoutes.autherPage.name,
      pageBuilder: (context, state) {
        var hadithBooksEnum = HadithBooksEnumCodec().decoder.convert(state.extra as String);
        return PageRouteWithTransition.scaleTransation(child: AutherPage(hadithBooksEnum: hadithBooksEnum));
      },
    ),
    GoRoute(
      path: AppRoutes.searchedHadithViewPage.path,
      name: AppRoutes.searchedHadithViewPage.name,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final hadith = HadithEntity.fromJson(extra['hadith'] as Map<String, dynamic>);
        final searchText = extra['searchText'] as String;
        final highlightTerms = (extra['highlightTerms'] as List?)?.cast<String>();
        return PageRouteWithTransition.sizeCenterTransation(
          child: SearchedHadithViewPage(
            hadith: hadith,
            searchText: searchText,
            highlightTerms: highlightTerms,
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.sharhManagerPage.path,
      name: AppRoutes.sharhManagerPage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(
          child: const SharhManagerPage(),
        );
      },
    ),
  ],
);
