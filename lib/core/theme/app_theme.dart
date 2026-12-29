import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFFAF7F2);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFFC67C4E);
  static const Color textDark = Color(0xFF2F2D2C);
  static const Color textSecondary = Color(0xFF7A726D);
  static const Color textMuted = Color(0xFFB5ADA6);
  static const Color chipBg = Color(0xFFF5F0E8);
  static const Color chipBorder = Color(0xFFE8E2DA);
  static const Color divider = Color(0xFFF5F0E8);
  static const Color navBorder = Color(0xFFF0EBE3);
  static const Color starYellow = Color(0xFFF4B740);
  static const Color selectedPinBg = Color(0xFF2F2D2C);

  static Color ratingBadgeBg = const Color(0xFFFFFFFF).withValues(alpha: 0.92);
  static Color priceBadgeBg = const Color(0xFF2F2D2C).withValues(alpha: 0.75);
}

class AppShadows {
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: const Color(0xFF2F2D2C).withValues(alpha: 0.08),
      offset: const Offset(0, 2),
      blurRadius: 12,
    ),
  ];

  static List<BoxShadow> mapCardShadow = [
    BoxShadow(
      color: const Color(0xFF2F2D2C).withValues(alpha: 0.12),
      offset: const Offset(0, 4),
      blurRadius: 20,
    ),
  ];
}

class AppRadii {
  static BorderRadius feedCard = BorderRadius.circular(20);
  static BorderRadius searchCard = BorderRadius.circular(16);
  static BorderRadius searchBar = BorderRadius.circular(16);
  static BorderRadius filterChip = BorderRadius.circular(20);
  static BorderRadius tagHome = BorderRadius.circular(12);
  static BorderRadius tagSearch = BorderRadius.circular(10);
  static BorderRadius badge = BorderRadius.circular(10);
  static BorderRadius mapPreviewCard = BorderRadius.circular(20);
  static BorderRadius thumbnailLarge = BorderRadius.circular(14);
  static BorderRadius thumbnailSmall = BorderRadius.circular(12);
  static BorderRadius statsCard = BorderRadius.circular(16);
  static BorderRadius settingsList = BorderRadius.circular(16);
  static BorderRadius settingsIcon = BorderRadius.circular(10);
  static BorderRadius logoutButton = BorderRadius.circular(14);
  static BorderRadius openButton = BorderRadius.circular(12);
}
