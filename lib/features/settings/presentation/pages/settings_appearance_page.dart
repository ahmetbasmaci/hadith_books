import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

/// Nested Settings sub-page for Language, Theme, Font Style, and Font Size + Live Preview.
class SettingsAppearancePage extends StatelessWidget {
  const SettingsAppearancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: AppSizes.xxLargeSpace),
      child: Column(
        children: [
          VerticalSpace.small(),
          const LocaleListTile(),
          VerticalSpace.small(),
          const ThemeListTile(),
          VerticalSpace.small(),
          const ChangeHadithFontStyleListTile(),
          VerticalSpace.small(),
          const ChangeFontSizeListTile(useShasow: true),
        ],
      ),
    );
  }
}
