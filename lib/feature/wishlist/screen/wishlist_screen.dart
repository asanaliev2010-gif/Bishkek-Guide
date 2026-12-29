import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

import 'package:untitled6/core/theme/app_theme.dart';
import '../../auth/block/auth_bloc.dart';
import '../../auth/block/auth_state.dart';
import '../../Home/block/places_bloc.dart';
import '../../Home/block/places_event.dart';
import '../../Home/block/places_state.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    String currentUid = '';
    if (authState is Authenticated) {
      currentUid = authState.user.uid;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.only(top: 16, left: 24, right: 24, bottom: 20),
              child: BlocBuilder<PlacesBloc, PlacesState>(
                builder: (context, state) {
                  final favoritePlaces = state.allPlaces
                      .where((place) => state.userFavorites.contains(place.id))
                      .toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Favorites',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${favoritePlaces.length} saved places',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Body List / Empty state
            Expanded(
              child: BlocBuilder<PlacesBloc, PlacesState>(
                builder: (context, state) {
                  final favoritePlaces = state.allPlaces
                      .where((place) => state.userFavorites.contains(place.id))
                      .toList();

                  if (favoritePlaces.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 64,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Пока нет избранных мест',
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
                    itemCount: favoritePlaces.length,
                    padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
                    itemBuilder: (context, index) {
                      final place = favoritePlaces[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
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
                              // Image Section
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
                                        child: const Icon(Icons.storefront,
                                            size: 48, color: AppColors.textSecondary),
                                      ),
                                    ),
                                  ),
                                  // Rating Badge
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
                                  // Heart Button (solid primary)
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
                                        }
                                      },
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.favorite,
                                            size: 14,
                                            color: AppColors.cardWhite,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Body Section
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            place.name,
                                            style: GoogleFonts.inter(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          place.avgCheck == 0
                                              ? '~0 сом'
                                              : '~${place.avgCheck} сом',
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on,
                                            size: 11, color: AppColors.primary),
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
                                          if (tag == 'quiet_work') label = 'Quiet work';
                                          if (tag == 'with_friends') label = 'With friends';
                                          if (tag == 'open_now') label = 'Open now';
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
}
