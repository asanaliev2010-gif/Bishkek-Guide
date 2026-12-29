import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

import 'package:untitled6/core/theme/app_theme.dart';
import '../../auth/block/auth_bloc.dart';
import '../../auth/block/auth_state.dart';
import '../block/places_bloc.dart';
import '../block/places_event.dart';
import '../block/places_state.dart';
import '../model/place_model.dart';

class PlaceDetailsScreen extends StatefulWidget {
  final String placeId;

  const PlaceDetailsScreen({
    super.key,
    required this.placeId,
  });

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  final _reviewTextController = TextEditingController();
  int _selectedRating = 5;

  @override
  void dispose() {
    _reviewTextController.dispose();
    super.dispose();
  }

  Future<void> _launchNavigation(double lat, double lng) async {
    final Uri url = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось открыть карту')),
        );
      }
    }
  }

  void _submitReview(String currentUserName) {
    final text = _reviewTextController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите текст отзыва')),
      );
      return;
    }

    context.read<PlacesBloc>().add(
          AddPlaceReview(
            placeId: widget.placeId,
            authorName: currentUserName.isNotEmpty
                ? currentUserName
                : 'Гость',
            rating: _selectedRating,
            text: text,
          ),
        );

    _reviewTextController.clear();
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Отзыв успешно добавлен!'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    String currentUid = '';
    String currentUserName = 'Пользователь';

    if (authState is Authenticated) {
      currentUid = authState.user.uid;
      currentUserName = authState.user.displayName.isNotEmpty
          ? authState.user.displayName
          : authState.user.email.split('@').first;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Детали заведения',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.textDark,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: BlocBuilder<PlacesBloc, PlacesState>(
        builder: (context, state) {
          final place = state.allPlaces.firstWhere(
            (p) => p.id == widget.placeId,
            orElse: () => Place(
              id: widget.placeId,
              name: 'Заведение не найдено',
              description: '',
              photoUrl: '',
              rating: 0.0,
              avgCheck: 0,
              address: '',
              lat: 42.8746,
              lng: 74.5898,
              tags: const [],
              isOpenNow: false,
            ),
          );

          final isFav = state.userFavorites.contains(place.id);
          final placeLatLng = LatLng(place.lat, place.lng);
          final placeReviews = state.reviews[place.id] ?? [];

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header image with overlay badges
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        place.photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppColors.chipBg,
                          child: const Icon(
                            Icons.storefront,
                            size: 64,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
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
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name and Favorite button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              place.name,
                              style: GoogleFonts.inter(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          GestureDetector(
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
                                    content: Text(
                                        'Авторизуйтесь для добавления в избранное'),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.cardWhite,
                                shape: BoxShape.circle,
                                boxShadow: AppShadows.cardShadow,
                              ),
                              child: Center(
                                child: Icon(
                                  isFav ? Icons.favorite : Icons.favorite_border,
                                  color: isFav ? AppColors.primary : AppColors.textSecondary,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Address
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: AppColors.primary, size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              place.address,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Tags
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: place.tags.map((tag) {
                          String label = tag;
                          if (tag == 'quiet_work') label = 'Quiet work';
                          if (tag == 'with_friends') label = 'With friends';
                          if (tag == 'open_now') label = 'Open now';
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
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
                      const SizedBox(height: 20),

                      // Description
                      Text(
                        'Описание',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        place.description,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Map section + Route Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Расположение',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () =>
                                _launchNavigation(place.lat, place.lng),
                            icon: const Icon(Icons.directions, size: 18),
                            label: const Text('Маршрут'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.cardWhite,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadii.openButton,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: AppRadii.mapPreviewCard,
                          boxShadow: AppShadows.cardShadow,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: placeLatLng,
                            initialZoom: 15.0,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'kg.bishkek.guide',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: placeLatLng,
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_pin,
                                    color: AppColors.primary,
                                    size: 40,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Reviews Header
                      Row(
                        children: [
                          const Icon(Icons.rate_review_outlined,
                              color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Отзывы (${placeReviews.length})',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Add Review Form
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: AppRadii.searchCard,
                          boxShadow: AppShadows.cardShadow,
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Оставить отзыв',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Star selector
                            Row(
                              children: [
                                Text(
                                  'Оценка: ',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Row(
                                  children: List.generate(5, (index) {
                                    final starRating = index + 1;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedRating = starRating;
                                        });
                                      },
                                      child: Icon(
                                        starRating <= _selectedRating
                                            ? Icons.star
                                            : Icons.star_border,
                                        color: AppColors.starYellow,
                                        size: 26,
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            TextField(
                              controller: _reviewTextController,
                              maxLines: 2,
                              style: GoogleFonts.inter(fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Поделитесь своими впечатлениями...',
                                hintStyle: GoogleFonts.inter(color: AppColors.textMuted),
                                filled: true,
                                fillColor: AppColors.chipBg,
                                border: OutlineInputBorder(
                                  borderRadius: AppRadii.thumbnailSmall,
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.all(12),
                              ),
                            ),
                            const SizedBox(height: 12),

                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed: () =>
                                    _submitReview(currentUserName),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.cardWhite,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppRadii.openButton,
                                  ),
                                ),
                                child: Text(
                                  'Отправить',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Reviews List
                      if (placeReviews.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Center(
                            child: Text(
                              'Отзывов пока нет. Будьте первым!',
                              style: GoogleFonts.inter(color: AppColors.textMuted),
                            ),
                          ),
                        )
                      else
                        ...placeReviews.map((review) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: AppColors.cardWhite,
                              borderRadius: AppRadii.searchCard,
                              boxShadow: AppShadows.cardShadow,
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      review.authorName,
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    Row(
                                      children: List.generate(5, (i) {
                                        return Icon(
                                          i < review.rating
                                              ? Icons.star
                                              : Icons.star_border,
                                          size: 16,
                                          color: AppColors.starYellow,
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  review.text,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
