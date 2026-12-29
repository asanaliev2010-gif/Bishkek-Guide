import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:untitled6/core/theme/app_theme.dart';
import '../../auth/block/auth_bloc.dart';
import '../../auth/block/auth_state.dart';
import '../block/places_bloc.dart';
import '../block/places_event.dart';
import '../block/places_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _activeCategory = 'Coffee';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
            // Header & Search Bar
            Padding(
              padding: const EdgeInsets.only(top: 16, left: 24, right: 24, bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Search',
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: AppRadii.searchBar,
                      boxShadow: AppShadows.cardShadow,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(Icons.search, size: 16, color: AppColors.textMuted),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) {
                              context.read<PlacesBloc>().add(SearchPlaces(value));
                            },
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textDark,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Coffee shops, walks, places...',
                              hintStyle: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textMuted,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                              filled: false,
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              context.read<PlacesBloc>().add(const SearchPlaces(''));
                            },
                            child: const Icon(Icons.clear, size: 16, color: AppColors.textMuted),
                          ),
                        const SizedBox(width: 8),
                        const Icon(Icons.tune, size: 16, color: AppColors.primary),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Filter Chips Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              child: Row(
                children: [
                  _buildCategoryChip('All'),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Coffee'),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Restaurants'),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Walks'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Results count
            BlocBuilder<PlacesBloc, PlacesState>(
              builder: (context, state) {
                final count = state.filteredPlaces.length;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                  child: Text(
                    '$count results${state.searchQuery.isNotEmpty ? ' for "${state.searchQuery}"' : ''}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),

            // Results List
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
                          Icon(Icons.search_off, size: 64, color: AppColors.textMuted),
                          const SizedBox(height: 16),
                          Text(
                            'Ничего не найдено',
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
                    padding: const EdgeInsets.only(top: 4, left: 24, right: 24, bottom: 16),
                    itemBuilder: (context, index) {
                      final place = state.filteredPlaces[index];
                      final isFav = state.userFavorites.contains(place.id);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: AppRadii.searchCard,
                          boxShadow: AppShadows.cardShadow,
                        ),
                        child: InkWell(
                          borderRadius: AppRadii.searchCard,
                          onTap: () => context.push('/places/${place.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: AppRadii.thumbnailSmall,
                                  child: SizedBox(
                                    width: 72,
                                    height: 72,
                                    child: Image.network(
                                      place.photoUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          Container(
                                        color: AppColors.chipBg,
                                        child: const Icon(Icons.coffee,
                                            size: 24, color: AppColors.primary),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              place.name,
                                              style: GoogleFonts.inter(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textDark,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.star,
                                                  size: 10, color: AppColors.starYellow),
                                              const SizedBox(width: 3),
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
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on,
                                              size: 10, color: AppColors.primary),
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
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 4,
                                          runSpacing: 4,
                                          children: place.tags.map((tag) {
                                            String label = tag;
                                            if (tag == 'quiet_work') label = 'Quiet work';
                                            if (tag == 'with_friends') label = 'With friends';
                                            if (tag == 'open_now') label = 'Open now';
                                            return Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: AppColors.chipBg,
                                                borderRadius: AppRadii.tagSearch,
                                              ),
                                              child: Text(
                                                label,
                                                style: GoogleFonts.inter(
                                                  fontSize: 10,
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
                                const SizedBox(width: 8),
                                GestureDetector(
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
                                  child: Icon(
                                    isFav ? Icons.favorite : Icons.favorite_border,
                                    size: 20,
                                    color: isFav ? AppColors.primary : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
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

  Widget _buildCategoryChip(String label) {
    final isSelected = _activeCategory == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeCategory = label;
        });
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
