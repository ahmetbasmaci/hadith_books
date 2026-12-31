import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

/// Nested Settings sub-page for Chain visibility, Prophetic speech coloring, and Gharib highlights.
class SettingsReadingPage extends StatelessWidget {
  const SettingsReadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: AppSizes.xxLargeSpace),
      child: Column(
        children: [
          VerticalSpace.small(),
          const ReadingPreferencesCard(),
        ],
      ),
    );
  }
}
