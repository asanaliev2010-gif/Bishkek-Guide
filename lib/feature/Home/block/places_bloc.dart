import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/place_model.dart';
import '../model/place_review_model.dart';
import '../repotisory/places_repository.dart';
import 'places_event.dart';
import 'places_state.dart';

class PlacesBloc extends Bloc<PlacesEvent, PlacesState> {
  final PlacesRepository placesRepository;

  PlacesBloc({required this.placesRepository})
      : super(const PlacesState()) {
    on<LoadPlaces>(_onLoadPlaces);
    on<SearchPlaces>(_onSearchPlaces);
    on<ToggleTagFilter>(_onToggleTagFilter);
    on<ResetFilters>(_onResetFilters);
    on<ToggleFavoritePlace>(_onToggleFavoritePlace);
    on<LoadUserFavorites>(_onLoadUserFavorites);
    on<AddPlaceReview>(_onAddPlaceReview);
  }

  Future<void> _onLoadPlaces(
      LoadPlaces event, Emitter<PlacesState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final places = await placesRepository.getPlaces();
      List<String> favorites = state.userFavorites;

      if (event.uid != null && event.uid!.isNotEmpty) {
        favorites = await placesRepository.getUserFavorites(event.uid!);
      }

      final Map<String, List<PlaceReview>> reviewsMap = Map.from(state.reviews);
      for (final place in places) {
        // Fetch reviews from API/repository or fallback
        reviewsMap[place.id] = await placesRepository.getReviews(place.id);
      }

      final filtered = _applyFilters(
        places,
        state.searchQuery,
        state.selectedTags,
      );

      emit(state.copyWith(
        allPlaces: places,
        filteredPlaces: filtered,
        userFavorites: favorites,
        reviews: reviewsMap,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Ошибка загрузки мест',
      ));
    }
  }

  void _onSearchPlaces(SearchPlaces event, Emitter<PlacesState> emit) {
    final query = event.query.trim().toLowerCase();
    final filtered = _applyFilters(
      state.allPlaces,
      query,
      state.selectedTags,
    );
    emit(state.copyWith(
      searchQuery: query,
      filteredPlaces: filtered,
    ));
  }

  void _onToggleTagFilter(
      ToggleTagFilter event, Emitter<PlacesState> emit) {
    final updatedTags = Set<String>.from(state.selectedTags);
    if (updatedTags.contains(event.tag)) {
      updatedTags.remove(event.tag);
    } else {
      updatedTags.add(event.tag);
    }

    final filtered = _applyFilters(
      state.allPlaces,
      state.searchQuery,
      updatedTags,
    );

    emit(state.copyWith(
      selectedTags: updatedTags,
      filteredPlaces: filtered,
    ));
  }

  void _onResetFilters(ResetFilters event, Emitter<PlacesState> emit) {
    final filtered = _applyFilters(
      state.allPlaces,
      '',
      const {},
    );

    emit(state.copyWith(
      searchQuery: '',
      selectedTags: const {},
      filteredPlaces: filtered,
    ));
  }

  Future<void> _onLoadUserFavorites(
      LoadUserFavorites event, Emitter<PlacesState> emit) async {
    try {
      final favorites = await placesRepository.getUserFavorites(event.uid);
      emit(state.copyWith(userFavorites: favorites));
    } catch (_) {}
  }

  Future<void> _onToggleFavoritePlace(
      ToggleFavoritePlace event, Emitter<PlacesState> emit) async {
    final isFav = state.userFavorites.contains(event.placeId);
    final updatedFavorites = List<String>.from(state.userFavorites);

    if (isFav) {
      updatedFavorites.remove(event.placeId);
    } else {
      updatedFavorites.add(event.placeId);
    }

    emit(state.copyWith(userFavorites: updatedFavorites));

    try {
      await placesRepository.toggleFavorite(
        uid: event.uid,
        placeId: event.placeId,
        isFavorite: !isFav,
      );
    } catch (_) {
      emit(state.copyWith(userFavorites: state.userFavorites));
    }
  }

  Future<void> _onAddPlaceReview(
      AddPlaceReview event, Emitter<PlacesState> emit) async {
    final currentReviews =
        Map<String, List<PlaceReview>>.from(state.reviews);
    final placeReviews =
        List<PlaceReview>.from(currentReviews[event.placeId] ?? []);

    final newReview = PlaceReview(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      placeId: event.placeId,
      authorName:
          event.authorName.isNotEmpty ? event.authorName : 'Пользователь',
      rating: event.rating,
      text: event.text,
      createdAt: DateTime.now(),
    );

    placeReviews.insert(0, newReview);
    currentReviews[event.placeId] = placeReviews;

    emit(state.copyWith(reviews: currentReviews));

    try {
      await placesRepository.addReview(
        placeId: event.placeId,
        authorName: event.authorName,
        rating: event.rating,
        text: event.text,
      );
    } catch (_) {}
  }

  List<Place> _applyFilters(
    List<Place> places,
    String query,
    Set<String> tags,
  ) {
    return places.where((place) {
      if (query.isNotEmpty) {
        final matchesName = place.name.toLowerCase().contains(query);
        final matchesAddress = place.address.toLowerCase().contains(query);
        if (!matchesName && !matchesAddress) return false;
      }

      if (tags.isNotEmpty) {
        for (final tag in tags) {
          if (tag == 'open_now') {
            if (!place.isOpenNow) return false;
          } else {
            if (!place.tags.contains(tag)) return false;
          }
        }
      }

      return true;
    }).toList();
  }
}
