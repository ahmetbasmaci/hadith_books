import 'package:flutter/material.dart';

import '../../../../core/config/share_card_strings.dart';

enum HadithCardFormat { square, story }

class HadithCardTemplate {
  final String id;
  final String Function(bool isArabic) nameBuilder;
  final List<Color> backgroundGradient;
  final Color frameBorder;
  final Color primaryText;
  final Color secondaryText;
  final Color propheticText;
  final Color accent;
  final Color badgeBg;

  const HadithCardTemplate({
    required this.id,
    required this.nameBuilder,
    required this.backgroundGradient,
    required this.frameBorder,
    required this.primaryText,
    required this.secondaryText,
    required this.propheticText,
    required this.accent,
    required this.badgeBg,
  });

  static const HadithCardTemplate oliveLight = HadithCardTemplate(
    id: 'olive_light',
    nameBuilder: ShareCardStrings.templateOliveLight,
    backgroundGradient: [Color(0xFFF6F9F2), Color(0xFFE9F0DF)],
    frameBorder: Color(0xFF4C6B32),
    primaryText: Color(0xFF1E2618),
    secondaryText: Color(0xFF5D6B57),
    propheticText: Color(0xFF2D531B),
    accent: Color(0xFF4C6B32),
    badgeBg: Color(0x1F4C6B32),
  );

  static const HadithCardTemplate royalDark = HadithCardTemplate(
    id: 'royal_dark',
    nameBuilder: ShareCardStrings.templateRoyalDark,
    backgroundGradient: [Color(0xFF102030), Color(0xFF0A141E)],
    frameBorder: Color(0xFFD4AF37),
    primaryText: Color(0xFFF3F6FA),
    secondaryText: Color(0xFF9DB2C8),
    propheticText: Color(0xFFE8CE74),
    accent: Color(0xFFD4AF37),
    badgeBg: Color(0x24D4AF37),
  );

  static const HadithCardTemplate heritageParchment = HadithCardTemplate(
    id: 'heritage_parchment',
    nameBuilder: ShareCardStrings.templateParchment,
    backgroundGradient: [Color(0xFFFBF5E6), Color(0xFFF1E4C6)],
    frameBorder: Color(0xFF8C6239),
    primaryText: Color(0xFF2B2118),
    secondaryText: Color(0xFF6F5B48),
    propheticText: Color(0xFF6E3B16),
    accent: Color(0xFF8C6239),
    badgeBg: Color(0x1F8C6239),
  );

  static const HadithCardTemplate emeraldNight = HadithCardTemplate(
    id: 'emerald_night',
    nameBuilder: ShareCardStrings.templateEmerald,
    backgroundGradient: [Color(0xFF102B22), Color(0xFF0A1C16)],
    frameBorder: Color(0xFFB5E08C),
    primaryText: Color(0xFFF2F6EE),
    secondaryText: Color(0xFF9BB4A3),
    propheticText: Color(0xFFC8EFA3),
    accent: Color(0xFFB5E08C),
    badgeBg: Color(0x24B5E08C),
  );

  static const List<HadithCardTemplate> all = [
    oliveLight,
    royalDark,
    heritageParchment,
    emeraldNight,
  ];
}
