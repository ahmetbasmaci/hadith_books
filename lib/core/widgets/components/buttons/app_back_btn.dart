import 'package:flutter/material.dart';
import 'package:hadith_books/config/local/l10n.dart';
import 'package:hadith_books/core/core.dart';

class AppBackBtn extends StatelessWidget {
  const AppBackBtn({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppStrings.of(context).back,
      icon: AppIcons.backBtn,
      onPressed: onPressed ?? NavigatorHelper.pop,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    );
  }
}
