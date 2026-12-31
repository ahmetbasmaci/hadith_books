import 'package:flutter/material.dart';
import 'package:hadith_books/core/core.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    this.topPart,
    this.centerPart,
    this.bottomPart,
    this.isEndDrawer = false,
  });

  final Widget? topPart;
  final Widget? centerPart;
  final Widget? bottomPart;
  final bool isEndDrawer;

  @override
  Widget build(BuildContext context) {
    final width = (context.width * 0.86).clamp(300.0, 400.0);
    return Drawer(
      width: width,
      backgroundColor: context.themeColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: isEndDrawer
            ? const BorderRadiusDirectional.horizontal(start: Radius.circular(24))
            : const BorderRadiusDirectional.horizontal(end: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            if (topPart != null) topPart!,
            if (centerPart != null) Expanded(child: centerPart!),
            if (bottomPart != null) bottomPart!,
          ],
        ),
      ),
    );
  }
}
