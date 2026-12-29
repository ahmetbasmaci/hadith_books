import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

/// Nested Settings sub-page for Chain visibility, Prophetic speech coloring, and Hadith view mode.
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
          VerticalSpace.small(),
          const ChangeHadithViewTypeListTile(),
          BlocBuilder<ChangeHadithViewTypeCubit, ChangeHadithViewTypeState>(
            builder: (context, state) {
              if (state.hadithViewTypeEnum == HadithViewTypeEnum.scrolllable) {
                return AnimatedSwicherTransition(
                  child: Column(
                    children: [
                      VerticalSpace.small(),
                      const ExpandAllTextsSettingsListTile(useShasow: true),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}
