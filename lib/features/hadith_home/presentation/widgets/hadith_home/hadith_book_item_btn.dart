import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/core.dart';
import '../../../../../src/app_router.dart';
import '../../../../features.dart';

class HadithBookItemBtn extends StatelessWidget {
  const HadithBookItemBtn({
    super.key,
    required this.hadithBooksEnum,
  });

  final HadithBooksEnum hadithBooksEnum;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final radius = BorderRadius.circular(18);

    return StatefulBuilder(
      builder: (BuildContext context, setState) {
        return Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: radius,
            splashColor: colors.primary.withValues(alpha: 0.12),
            highlightColor: colors.primary.withValues(alpha: 0.06),
            onTap: () async {
              HapticFeedback.selectionClick();
              await NavigatorHelper.pushNamed(
                AppRoutes.hadithsViewPage,
                arguments: {'bookId': '${hadithBooksEnum.bookId}'},
              );
              if (context.mounted) {
                setState(() {});
              }
            },
            child: HadithBookItem(hadithBooksEnum: hadithBooksEnum),
          ),
        );
      },
    );
  }
}
