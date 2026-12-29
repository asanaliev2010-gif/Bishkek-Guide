import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../localization/app_localizations.dart';

class ScaffoldWithNestedNavigation extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNestedNavigation({
    super.key,
    required this.navigationShell,
  });

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = navigationShell.currentIndex;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        height: 72,
        decoration: const BoxDecoration(
          color: AppColors.cardWhite,
          border: Border(
            top: BorderSide(color: AppColors.navBorder, width: 1),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context,
              icon: Icons.home_filled,
              labelKey: 'home',
              isActive: currentIndex == 0,
              onTap: () => _onTap(0),
            ),
            _buildNavItem(
              context,
              icon: Icons.search,
              labelKey: 'search',
              isActive: currentIndex == 1,
              onTap: () => _onTap(1),
            ),
            _buildNavItem(
              context,
              icon: Icons.map_outlined,
              labelKey: 'map',
              isActive: currentIndex == 2,
              onTap: () => _onTap(2),
            ),
            _buildNavItem(
              context,
              icon: Icons.favorite,
              labelKey: 'favorites',
              isActive: currentIndex == 3,
              onTap: () => _onTap(3),
            ),
            _buildNavItem(
              context,
              icon: Icons.person,
              labelKey: 'profile',
              isActive: currentIndex == 4,
              onTap: () => _onTap(4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String labelKey,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final label = context.tr(labelKey);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 65,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
