import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:untitled6/core/theme/app_theme.dart';
import 'package:untitled6/core/localization/app_localizations.dart';
import 'package:untitled6/core/localization/language_cubit.dart';
import '../../auth/block/auth_bloc.dart';
import '../../auth/block/auth_event.dart';
import '../../auth/block/auth_state.dart';
import '../../Home/block/places_bloc.dart';
import '../../Home/block/places_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _customUserName = '';
  bool _notifNewPlaces = true;
  bool _notifPromos = true;
  bool _notifReminders = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            String userName = 'Aida Nurbekova';
            if (_customUserName.isNotEmpty) {
              userName = _customUserName;
            } else if (authState is Authenticated) {
              final name = authState.user.displayName;
              if (name.isNotEmpty) userName = name;
            }

            return BlocBuilder<PlacesBloc, PlacesState>(
              builder: (context, placesState) {
                final favoritesCount = placesState.userFavorites.length;
                final currentLangCode = context.watch<LanguageCubit>().state;
                String langName = 'Русский';
                if (currentLangCode == 'en') langName = 'English';
                if (currentLangCode == 'ky') langName = 'Кыргызча';

                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    // Profile Header
                    Padding(
                      padding: const EdgeInsets.only(top: 20, left: 24, right: 24, bottom: 24),
                      child: Column(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary, width: 3),
                            ),
                            child: ClipOval(
                              child: Container(
                                color: AppColors.chipBg,
                                child: Center(
                                  child: Text(
                                    userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                                    style: GoogleFonts.inter(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            userName,
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('coffee_explorer'),
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Stats Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatCard('$favoritesCount', context.tr('stat_favorites')),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard('8', context.tr('stat_reviews')),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard('24', context.tr('stat_visited')),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Settings List
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: AppRadii.settingsList,
                          boxShadow: AppShadows.cardShadow,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _buildSettingsRow(
                              icon: Icons.edit,
                              label: context.tr('edit_profile'),
                              showDivider: true,
                              onTap: () => _showEditProfileDialog(userName),
                            ),
                            _buildSettingsRow(
                              icon: Icons.notifications_none,
                              label: context.tr('notifications'),
                              showDivider: true,
                              onTap: () => _showNotificationsBottomSheet(),
                            ),
                            _buildSettingsRow(
                              icon: Icons.language,
                              label: context.tr('language'),
                              trailingValue: langName,
                              showDivider: true,
                              onTap: () => _showLanguageBottomSheet(context),
                            ),
                            _buildSettingsRow(
                              icon: Icons.shield_outlined,
                              label: context.tr('privacy'),
                              showDivider: true,
                              onTap: () => _showPrivacyDialog(),
                            ),
                            _buildSettingsRow(
                              icon: Icons.help_outline,
                              label: context.tr('help_center'),
                              showDivider: false,
                              onTap: () => _showHelpDialog(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Logout Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: GestureDetector(
                        onTap: () {
                          context.read<AuthBloc>().add(AuthSignOutRequested());
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: AppRadii.logoutButton,
                            border: Border.all(color: AppColors.chipBorder, width: 1.5),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.logout, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 6),
                              Text(
                                context.tr('log_out'),
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(String number, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: AppRadii.statsCard,
        boxShadow: AppShadows.cardShadow,
      ),
      child: Column(
        children: [
          Text(
            number,
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsRow({
    required IconData icon,
    required String label,
    String? trailingValue,
    required bool showDivider,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                )
              : null,
        ),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.chipBg,
                    borderRadius: AppRadii.settingsIcon,
                  ),
                  child: Center(
                    child: Icon(icon, size: 14, color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                if (trailingValue != null) ...[
                  Text(
                    trailingValue,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                const Icon(Icons.chevron_right, size: 12, color: AppColors.textMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('language'),
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Русский'),
                trailing: context.read<LanguageCubit>().state == 'ru'
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  context.read<LanguageCubit>().setLanguage('ru');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('English'),
                trailing: context.read<LanguageCubit>().state == 'en'
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  context.read<LanguageCubit>().setLanguage('en');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Кыргызча'),
                trailing: context.read<LanguageCubit>().state == 'ky'
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  context.read<LanguageCubit>().setLanguage('ky');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditProfileDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.tr('edit_profile')),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: context.tr('enter_name'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.tr('cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () {
                setState(() {
                  _customUserName = controller.text.trim();
                });
                Navigator.pop(context);
              },
              child: Text(context.tr('save')),
            ),
          ],
        );
      },
    );
  }

  void _showNotificationsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('notifications'),
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: Text(context.tr('new_places_notif')),
                    value: _notifNewPlaces,
                    onChanged: (val) {
                      setModalState(() => _notifNewPlaces = val);
                      setState(() {});
                    },
                  ),
                  SwitchListTile(
                    title: Text(context.tr('promos_notif')),
                    value: _notifPromos,
                    onChanged: (val) {
                      setModalState(() => _notifPromos = val);
                      setState(() {});
                    },
                  ),
                  SwitchListTile(
                    title: Text(context.tr('reminders_notif')),
                    value: _notifReminders,
                    onChanged: (val) {
                      setModalState(() => _notifReminders = val);
                      setState(() {});
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.tr('privacy_title')),
          content: Text(context.tr('privacy_text')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        );
      },
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.tr('help_title')),
          content: Text(context.tr('help_text')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        );
      },
    );
  }
}
