import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/config/local/l10n.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/src/injection_manager.dart';

import '../../../features.dart';

class AppSearchDelegate extends SearchDelegate {
  AppSearchDelegate({required this.child});

  final Widget Function(String query) child;

  late final FavoriteCubit _favoriteCubit = InjectionManager.instance.favoriteCubit;
  late final HadithViewCubit _hadithViewCubit = InjectionManager.instance.hadithViewCubit;
  late final SearchCubit _searchCubit = InjectionManager.instance.searchCubit;

  @override
  String get searchFieldLabel => AppStrings.of(AppConstants.context).search;

  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    return theme.copyWith(
      scaffoldBackgroundColor: colors.background,
      iconTheme: IconThemeData(color: colors.primary, size: AppSizes.icon),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: colors.background,
        iconTheme: IconThemeData(color: colors.secondary, size: AppSizes.icon),
        titleTextStyle: AppStyles.titleMeduim.copyWith(color: colors.onBackground),
        toolbarTextStyle: AppStyles.normal.copyWith(color: colors.onBackground),
      ),
      textTheme: theme.textTheme.apply(
        bodyColor: colors.onBackground,
        displayColor: colors.onBackground,
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: colors.primary),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.transparent,
        hintStyle: AppStyles.normal.copyWith(color: colors.natural),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: colors.natural.withOpacity(0.4)),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          iconSize: WidgetStateProperty.all<double>(AppSizes.icon),
          foregroundColor: WidgetStateProperty.all<Color>(colors.secondary),
        ),
      ),
    );
  }

  @override
  void close(BuildContext context, result) {
    super.close(context, result);
    _hadithViewCubit.close();
    _favoriteCubit.close();
    _searchCubit.close();
  }

  @override
  List<Widget>? buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            tooltip: AppStrings.of(context).close,
            icon: AppIcons.close,
            onPressed: () {
              query = '';
              showSuggestions(context);
            },
          ),
        IconButton(
          tooltip: AppStrings.of(context).search,
          icon: AppIcons.search,
          color: context.themeColors.secondary,
          onPressed: () => showResults(context),
        ),
        const HadithViewPopupButton(showFontSizeOption: true, shoHadithViewTypeOption: false),
      ];

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      tooltip: AppStrings.of(context).back,
      icon: AppIcons.backBtn,
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _body(context: context);

  @override
  Widget buildSuggestions(BuildContext context) => _body(context: context);

  Widget _body({required BuildContext context}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _favoriteCubit),
        BlocProvider.value(value: _hadithViewCubit),
        BlocProvider.value(value: _searchCubit),
      ],
      child: Container(
        color: context.theme.scaffoldBackgroundColor,
        child: child(query),
      ),
    );
  }
}
