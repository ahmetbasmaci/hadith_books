import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/features/features.dart';

/// Typography tokens enforcing strict separation between:
/// - UI chrome typography (clean Naskh for Arabic, Montserrat for English)
/// - Classical Hadith reading typography (user's chosen font among 8 classical fonts)
abstract class AppStyles {
  AppStyles._();
  static const double _xSmallFontSize = 12;
  static const double _smallFontSize = 13.5;
  static const double _defaultFontSize = 15.5;
  static const double _titleFontSize = 17.5;
  static const double _titleMediumFontSize = 19.5;
  static const double _titleBigFontSize = 22.5;
  static const double _titleXBigFontSize = 25.5;

  static TextStyle get hadithContentFontStyle {
    final ctx = AppConstants.navigatorKey.currentContext;
    if (ctx == null) {
      return TextStyle(
        fontFamily: AppFontsEnum.uthmanic.name,
        fontSize: 18,
        height: 1.85,
      );
    }
    return TextStyle(
      fontFamily: ctx.read<ChangeHadithFontStyleCubit>().state.hadithFontStyleEnum.name,
      fontSize: ctx.read<ChangeFontSizeSliderCubit>().state.fontSize,
      height: ctx.isArabicLang ? 1.85 : 1.6,
    );
  }

  static TextStyle get _defaultFontStyle {
    final ctx = AppConstants.navigatorKey.currentContext;
    final isArabic = ctx?.isArabicLang ?? true;
    return TextStyle(
      fontFamily: isArabic ? AppFontsEnum.naskh.name : 'Montserrat',
    );
  }

  static TextStyle get xSmall => _defaultFontStyle.copyWith(
        fontSize: ResponsiveManager.responsiveFontSize(_xSmallFontSize),
        height: 1.35,
      );

  static TextStyle get small => _defaultFontStyle.copyWith(
        fontSize: ResponsiveManager.responsiveFontSize(_smallFontSize),
        height: 1.45,
      );

  static TextStyle get normal => _defaultFontStyle.copyWith(
        fontSize: ResponsiveManager.responsiveFontSize(_defaultFontSize),
        height: 1.45,
      );

  static TextStyle get titleSmall => _defaultFontStyle.copyWith(
        fontSize: ResponsiveManager.responsiveFontSize(_titleFontSize),
        fontWeight: FontWeight.w600,
        height: 1.35,
      );

  static TextStyle get titleMeduim => _defaultFontStyle.copyWith(
        fontSize: ResponsiveManager.responsiveFontSize(_titleMediumFontSize),
        height: 1.35,
      );

  static TextStyle get titleBig => _defaultFontStyle.copyWith(
        fontSize: ResponsiveManager.responsiveFontSize(_titleBigFontSize),
        height: 1.3,
      );

  static TextStyle get titleXBig => _defaultFontStyle.copyWith(
        fontSize: ResponsiveManager.responsiveFontSize(_titleXBigFontSize),
        height: 1.25,
      );
}
