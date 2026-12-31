import 'package:flutter/material.dart';
import 'package:hadith_books/core/core.dart';

class AppIcons {
  AppIcons._();

  static const double _actionSize = 21.0;

  static Icon get darkMode => const Icon(Icons.dark_mode_outlined);
  static Icon get lightMode => const Icon(Icons.light_mode_outlined);
  static Icon get language => const Icon(Icons.language_rounded);
  static Icon get backBtn => const Icon(Icons.arrow_back_ios_new_rounded, size: 20);
  static Icon get forwordBtn => const Icon(Icons.arrow_forward_ios_rounded, size: 18);
  static Icon get settings => const Icon(Icons.settings_outlined);
  static Icon get moreVert => const Icon(Icons.more_vert_rounded);
  static Icon get favoriteFilled => const Icon(Icons.favorite_rounded, size: _actionSize);
  static Icon get favorite => const Icon(Icons.favorite_border_rounded, size: _actionSize);
  static Icon get search => const Icon(Icons.search_rounded);
  static Icon get menu => const Icon(Icons.format_list_bulleted_rounded);
  static Icon optinosVertical = const Icon(Icons.more_vert_rounded);
  static Icon get filter => const Icon(Icons.filter_list_rounded);
  static Icon checked({Color? color}) => Icon(Icons.check_circle_rounded, color: color);
  static Icon unCheck({Color? color}) => Icon(Icons.radio_button_unchecked_rounded, color: color);
  static Icon checkSomeItems({Color? color}) => Icon(Icons.circle, color: color);
  static Icon get fontSize => const Icon(Icons.format_size_rounded);
  static Icon get code => const Icon(Icons.code_rounded);
  static Icon get info => const Icon(Icons.info_outline_rounded);
  static Icon get close => const Icon(Icons.close_rounded);
  static Icon get hadithViewType => const Icon(Icons.view_week_outlined);
  static Icon get expandAllTexts => const Icon(Icons.unfold_more_rounded);
  static Icon get bookInfo => const Icon(Icons.menu_book_outlined);
  static Icon get imamInfo => const Icon(Icons.person_outline_rounded);
  static Icon get home => const Icon(Icons.home_outlined);
  static Icon get refresh => const Icon(Icons.refresh_rounded);
  static Icon arrowDown(Color? color) => Icon(Icons.keyboard_arrow_down_rounded, color: color);
  static Icon arrowUp(Color? color) => Icon(Icons.keyboard_arrow_up_rounded, color: color);

  static Icon shareIcon({Key? key, Color? color}) =>
      Icon(Icons.share_outlined, size: _actionSize, color: color, key: key);

  static Icon copyIcon({Key? key, Color? color}) =>
      Icon(Icons.content_copy_rounded, size: _actionSize, color: color, key: key);
  static Icon copyFillIcon({Key? key, Color? color}) =>
      Icon(Icons.check_rounded, size: _actionSize, color: color, key: key);

  static Icon favoriteIcon({Key? key, Color? color}) =>
      Icon(Icons.favorite_border_rounded, size: _actionSize, color: color, key: key);
  static Icon favoriteFilledIcon({Key? key, Color? color}) =>
      Icon(Icons.favorite_rounded, size: _actionSize, color: color, key: key);

  static Icon noteIcon({Key? key, Color? color}) =>
      Icon(Icons.edit_note_rounded, size: _actionSize, color: color, key: key);
  static Icon noteFilledIcon({Key? key, Color? color}) =>
      Icon(Icons.sticky_note_2_rounded, size: _actionSize, color: color, key: key);

  static Icon folderIcon({Key? key, Color? color}) =>
      Icon(Icons.folder_outlined, size: _actionSize, color: color, key: key);

  static Widget get animatedLightDark {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 200),
      firstChild: lightMode,
      secondChild: darkMode,
      crossFadeState: AppConstants.context.theme.brightness == Brightness.dark
          ? CrossFadeState.showFirst
          : CrossFadeState.showSecond,
    );
  }

  static Widget animatedCheck3State(bool isAllItemsChecked, bool isHaveItemsSelected, {Color? color}) {
    bool isHaveItemsSelectedAndNotAll = isHaveItemsSelected && !isAllItemsChecked;
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 200),
      firstChild: checkSomeItems(color: color),
      secondChild: animatedCheck(isAllItemsChecked, color: color),
      crossFadeState: isHaveItemsSelectedAndNotAll ? CrossFadeState.showFirst : CrossFadeState.showSecond,
    );
  }

  static Widget animatedCheck(bool isChecked, {Color? color}) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 200),
      firstChild: checked(color: color),
      secondChild: unCheck(color: color),
      crossFadeState: isChecked ? CrossFadeState.showFirst : CrossFadeState.showSecond,
    );
  }
}
