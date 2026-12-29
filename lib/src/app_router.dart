import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hadith_books/config/local/l10n.dart';
import 'package:hadith_books/src/src.dart';

import '../core/core.dart';
import '../features/features.dart';

class _StandaloneRouteScaffold extends StatelessWidget {
  const _StandaloneRouteScaffold({
    required this.titleBuilder,
    required this.child,
  });

  final String Function(BuildContext context) titleBuilder;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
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
                      titleBuilder(context),
                      style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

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
  gradingMethodologyPage("/gradingMethodologyPage"),
  settingsAppearancePage("/settingsAppearancePage"),
  settingsReadingPage("/settingsReadingPage"),
  settingsScholarlyPage("/settingsScholarlyPage"),
  settingsNotificationsPage("/settingsNotificationsPage"),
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
        return PageRouteWithTransition.slideRTLTransation(
          child: _StandaloneRouteScaffold(
            titleBuilder: (ctx) => AppStrings.of(ctx).settings,
            child: const SettingsPage(),
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.favoritepage.path,
      name: AppRoutes.favoritepage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(
          child: BlocProvider(
            create: (context) => InjectionManager.instance.favoriteCubit,
            child: _StandaloneRouteScaffold(
              titleBuilder: (ctx) => AppStrings.of(ctx).favorite,
              child: const FavoritePage(),
            ),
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
            child: _StandaloneRouteScaffold(
              titleBuilder: (ctx) => AppStrings.of(ctx).howAreWe,
              child: const AppDeveloperPage(),
            ),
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
    GoRoute(
      path: AppRoutes.gradingMethodologyPage.path,
      name: AppRoutes.gradingMethodologyPage.name,
      pageBuilder: (context, state) {
        final bookId = state.extra is int ? state.extra as int : null;
        return PageRouteWithTransition.slideRTLTransation(
          child: GradingMethodologyPage(highlightBookId: bookId),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.settingsAppearancePage.path,
      name: AppRoutes.settingsAppearancePage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(
          child: _StandaloneRouteScaffold(
            titleBuilder: (ctx) => SettingsStrings.appearanceTitle(ctx.isArabicLang),
            child: const SettingsAppearancePage(),
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.settingsReadingPage.path,
      name: AppRoutes.settingsReadingPage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(
          child: _StandaloneRouteScaffold(
            titleBuilder: (ctx) => SettingsStrings.readingTitle(ctx.isArabicLang),
            child: const SettingsReadingPage(),
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.settingsScholarlyPage.path,
      name: AppRoutes.settingsScholarlyPage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(
          child: _StandaloneRouteScaffold(
            titleBuilder: (ctx) => SettingsStrings.scholarlyTitle(ctx.isArabicLang),
            child: const SettingsScholarlyPage(),
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.settingsNotificationsPage.path,
      name: AppRoutes.settingsNotificationsPage.name,
      pageBuilder: (context, state) {
        return PageRouteWithTransition.slideRTLTransation(
          child: _StandaloneRouteScaffold(
            titleBuilder: (ctx) => SettingsStrings.notificationsTitle(ctx.isArabicLang),
            child: const SettingsNotificationsPage(),
          ),
        );
      },
    ),
  ],
);
