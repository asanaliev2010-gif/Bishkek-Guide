import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:untitled6/core/theme/app_theme.dart';
import '../block/places_bloc.dart';
import '../block/places_state.dart';
import '../model/place_model.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Place? _selectedPlace;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<PlacesBloc, PlacesState>(
        builder: (context, state) {
          final places = state.allPlaces;

          return Stack(
            children: [
              // Base Map Layer
              FlutterMap(
                options: MapOptions(
                  initialCenter: const LatLng(42.8746, 74.5898),
                  initialZoom: 13.5,
                  onTap: (tapPosition, point) {
                    setState(() {
                      _selectedPlace = null;
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'kg.bishkek.guide',
                  ),
                  MarkerLayer(
                    markers: places.map((place) {
                      final isSelected = _selectedPlace?.id == place.id;
                      final size = isSelected ? 44.0 : 36.0;
                      return Marker(
                        point: LatLng(place.lat, place.lng),
                        width: size,
                        height: size,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedPlace = place;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.selectedPinBg
                                  : AppColors.primary,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(18),
                                topRight: Radius.circular(18),
                                bottomRight: Radius.circular(18),
                                bottomLeft: Radius.zero,
                              ),
                              boxShadow: AppShadows.mapCardShadow,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.coffee,
                                color: AppColors.cardWhite,
                                size: isSelected ? 20 : 16,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),

              // Search Bar Overlay at top
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                left: 24,
                right: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: AppRadii.searchBar,
                    boxShadow: AppShadows.mapCardShadow,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.search, size: 16, color: AppColors.textMuted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Search on map...',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      const Icon(Icons.tune, size: 16, color: AppColors.primary),
                    ],
                  ),
                ),
              ),

              // Floating Preview Card (bottom 88, left 16, right 16)
              if (_selectedPlace != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 88, // 72 nav height + 16 gap
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: AppRadii.mapPreviewCard,
                      boxShadow: AppShadows.mapCardShadow,
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: AppRadii.thumbnailLarge,
                          child: SizedBox(
                            width: 80,
                            height: 80,
                            child: Image.network(
                              _selectedPlace!.photoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                color: AppColors.chipBg,
                                child: const Icon(Icons.storefront,
                                    color: AppColors.textSecondary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      _selectedPlace!.name,
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textDark,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star,
                                          size: 10, color: AppColors.starYellow),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${_selectedPlace!.rating}',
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
                                      _selectedPlace!.address,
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
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _selectedPlace!.avgCheck == 0
                                        ? '~0 сом'
                                        : '~${_selectedPlace!.avgCheck} сом',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      context.push('/places/${_selectedPlace!.id}');
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: AppColors.cardWhite,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 6),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: AppRadii.openButton,
                                      ),
                                    ),
                                    child: Text(
                                      'Open',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.cardWhite,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
