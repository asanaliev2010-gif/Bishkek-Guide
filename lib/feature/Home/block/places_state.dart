import 'package:equatable/equatable.dart';
import '../model/place_model.dart';
import '../model/place_review_model.dart';

class PlacesState extends Equatable {
  final List<Place> allPlaces;
  final List<Place> filteredPlaces;
  final List<String> userFavorites;
  final Map<String, List<PlaceReview>> reviews;
  final String searchQuery;
  final Set<String> selectedTags;
  final bool isLoading;
  final String? errorMessage;

  const PlacesState({
    this.allPlaces = const [],
    this.filteredPlaces = const [],
    this.userFavorites = const [],
    this.reviews = const {},
    this.searchQuery = '',
    this.selectedTags = const {},
    this.isLoading = false,
    this.errorMessage,
  });

  PlacesState copyWith({
    List<Place>? allPlaces,
    List<Place>? filteredPlaces,
    List<String>? userFavorites,
    Map<String, List<PlaceReview>>? reviews,
    String? searchQuery,
    Set<String>? selectedTags,
    bool? isLoading,
    String? errorMessage,
  }) {
    return PlacesState(
      allPlaces: allPlaces ?? this.allPlaces,
      filteredPlaces: filteredPlaces ?? this.filteredPlaces,
      userFavorites: userFavorites ?? this.userFavorites,
      reviews: reviews ?? this.reviews,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTags: selectedTags ?? this.selectedTags,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        allPlaces,
        filteredPlaces,
        userFavorites,
        reviews,
        searchQuery,
        selectedTags,
        isLoading,
        errorMessage,
      ];
}
