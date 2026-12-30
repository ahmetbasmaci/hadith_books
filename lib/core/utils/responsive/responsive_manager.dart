import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ResponsiveManager {
  ResponsiveManager._();

  //! FONTS
  static double responsiveFontSize(double fontSize) {
    final scaleFactor = _getScaleFactor();
    return (fontSize * scaleFactor).clamp(fontSize * 0.92, fontSize * 1.14);
  }

  //! ICONS
  static double responsiveIconSize(double iconSize) {
    final scaleFactor = _getScaleFactor();
    return (iconSize * scaleFactor).clamp(iconSize * 0.85, iconSize * 1.2);
  }

  //! CONTAINERS
  static double responsiveContainerSize(double size) {
    final scaleFactor = _getScaleFactor();
    return (size * scaleFactor).clamp(size * 0.9, size * 1.18);
  }

  static double _getScaleFactor() {
    final dispatcher = PlatformDispatcher.instance;
    if (dispatcher.views.isEmpty) return 1.0;
    final view = dispatcher.views.first;
    final physicalWidth = view.physicalSize.width;
    final devicePixelRatio = view.devicePixelRatio;
    if (devicePixelRatio <= 0 || physicalWidth <= 0) return 1.0;
    final width = physicalWidth / devicePixelRatio;
    return _getScaleFactorByWidth(width);
  }

  /// Monotonic scale curve — eliminates the abrupt jump at 600px on large phones & iPads.
  static double _getScaleFactorByWidth(double width) {
    if (width <= 360) return 0.92;
    if (width <= 430) return 0.92 + ((width - 360) / 70) * 0.08;
    if (width <= 768) return 1.00 + ((width - 430) / 338) * 0.06;
    if (width <= 1200) return 1.06 + ((width - 768) / 432) * 0.06;
    return 1.12;
  }

  static bool isTablet(BuildContext context) => MediaQuery.sizeOf(context).width >= 680;
}
