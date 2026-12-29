import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

import 'package:untitled6/core/theme/app_theme.dart';
import 'package:untitled6/core/localization/app_localizations.dart';
import '../../auth/block/auth_bloc.dart';
import '../../auth/block/auth_state.dart';
import '../block/places_bloc.dart';
import '../block/places_event.dart';
import '../block/places_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    String? uid;
    if (authState is Authenticated) {
      uid = authState.user.uid;
    }
    context.read<PlacesBloc>().add(LoadPlaces(uid: uid));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    String currentUid = '';
    String userName = 'Aida';
    if (authState is Authenticated) {
      currentUid = authState.user.uid;
      final name = authState.user.displayName;
      if (name.isNotEmpty) {
        userName = name;
      } else if (authState.user.email.isNotEmpty) {
        userName = authState.user.email.split('@').first;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.only(top: 16, left: 24, right: 24, bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${context.tr('good_morning')}, $userName',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('bishkek_guide'),
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: AppRadii.settingsIcon,
                      boxShadow: AppShadows.cardShadow,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.notifications_none,
                        size: 18,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Filter Chips Row
            BlocBuilder<PlacesBloc, PlacesState>(
              builder: (context, state) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(top: 4, left: 24, right: 24, bottom: 16),
                  child: Row(
                    children: [
                      _buildFilterChip(
                        context,
                        label: context.tr('quiet_work'),
                        tag: 'quiet_work',
                        isSelected: state.selectedTags.contains('quiet_work'),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        context,
                        label: context.tr('with_friends'),
                        tag: 'with_friends',
                        isSelected: state.selectedTags.contains('with_friends'),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        context,
                        label: context.tr('open_now'),
                        tag: 'open_now',
                        isSelected: state.selectedTags.contains('open_now'),
                      ),
                      if (state.selectedTags.isNotEmpty ||
                          state.searchQuery.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.refresh, size: 16, color: AppColors.textSecondary),
                          label: Text(
                            context.tr('reset'),
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          backgroundColor: AppColors.cardWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.filterChip,
                            side: const BorderSide(color: AppColors.chipBorder),
                          ),
                          onPressed: () {
                            _searchController.clear();
                            context.read<PlacesBloc>().add(ResetFilters());
                          },
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),

            // Feed list
            Expanded(
              child: BlocBuilder<PlacesBloc, PlacesState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }

                  if (state.filteredPlaces.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.storefront_outlined, size: 64, color: AppColors.textMuted),
                          const SizedBox(height: 16),
                          Text(
                            context.tr('no_places'),
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: state.filteredPlaces.length,
                    padding: const EdgeInsets.only(top: 0, left: 24, right: 24, bottom: 16),
                    itemBuilder: (context, index) {
                      final place = state.filteredPlaces[index];
                      final isFav = state.userFavorites.contains(place.id);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: AppRadii.feedCard,
                          boxShadow: AppShadows.cardShadow,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push('/places/${place.id}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image Section with Overlays
                              Stack(
                                children: [
                                  AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: Image.network(
                                      place.photoUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          Container(
                                        color: AppColors.chipBg,
                                        child: const Icon(
                                          Icons.storefront,
                                          size: 48,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Rating Badge (top 12, left 12)
                                  Positioned(
                                    top: 12,
                                    left: 12,
                                    child: ClipRRect(
                                      borderRadius: AppRadii.badge,
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4, horizontal: 10),
                                          decoration: BoxDecoration(
                                            color: AppColors.ratingBadgeBg,
                                            borderRadius: AppRadii.badge,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.star,
                                                  size: 12, color: AppColors.starYellow),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${place.rating}',
                                                style: GoogleFonts.inter(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Heart Button (top 12, right 12)
                                  Positioned(
                                    top: 12,
                                    right: 12,
                                    child: GestureDetector(
                                      onTap: () {
                                        if (currentUid.isNotEmpty) {
                                          context.read<PlacesBloc>().add(
                                                ToggleFavoritePlace(
                                                  uid: currentUid,
                                                  placeId: place.id,
                                                ),
                                              );
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Авторизуйтесь для избранного'),
                                            ),
                                          );
                                        }
                                      },
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: AppColors.ratingBadgeBg,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Icon(
                                            isFav ? Icons.favorite : Icons.favorite_border,
                                            size: 14,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Price Badge (bottom 12, right 12)
                                  Positioned(
                                    bottom: 12,
                                    right: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4, horizontal: 10),
                                      decoration: BoxDecoration(
                                        color: AppColors.priceBadgeBg,
                                        borderRadius: AppRadii.badge,
                                      ),
                                      child: Text(
                                        place.avgCheck == 0
                                            ? '~0 сом'
                                            : '~${place.avgCheck} сом',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.cardWhite,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Body Section
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 14, left: 16, right: 16, bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      place.name,
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on,
                                          size: 11,
                                          color: AppColors.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            place.address,
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              color: AppColors.textSecondary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (place.tags.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: place.tags.map((tag) {
                                          String label = tag;
                                          if (tag == 'quiet_work') label = context.tr('quiet_work');
                                          if (tag == 'with_friends') label = context.tr('with_friends');
                                          if (tag == 'open_now') label = context.tr('open_now');
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: AppColors.chipBg,
                                              borderRadius: AppRadii.tagHome,
                                            ),
                                            child: Text(
                                              label,
                                              style: GoogleFonts.inter(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required String tag,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        context.read<PlacesBloc>().add(ToggleTagFilter(tag));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.cardWhite,
          borderRadius: AppRadii.filterChip,
          border: isSelected
              ? null
              : Border.all(color: AppColors.chipBorder, width: 1),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.cardWhite : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
