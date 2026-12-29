import 'package:equatable/equatable.dart';

abstract class PlacesEvent extends Equatable {
  const PlacesEvent();

  @override
  List<Object?> get props => [];
}

class LoadPlaces extends PlacesEvent {
  final String? uid;

  const LoadPlaces({this.uid});

  @override
  List<Object?> get props => [uid];
}

class SearchPlaces extends PlacesEvent {
  final String query;

  const SearchPlaces(this.query);

  @override
  List<Object?> get props => [query];
}

class ToggleTagFilter extends PlacesEvent {
  final String tag;

  const ToggleTagFilter(this.tag);

  @override
  List<Object?> get props => [tag];
}

class ResetFilters extends PlacesEvent {}

class ToggleFavoritePlace extends PlacesEvent {
  final String uid;
  final String placeId;

  const ToggleFavoritePlace({
    required this.uid,
    required this.placeId,
  });

  @override
  List<Object?> get props => [uid, placeId];
}

class LoadUserFavorites extends PlacesEvent {
  final String uid;

  const LoadUserFavorites(this.uid);

  @override
  List<Object?> get props => [uid];
}

class AddPlaceReview extends PlacesEvent {
  final String placeId;
  final String authorName;
  final int rating;
  final String text;

  const AddPlaceReview({
    required this.placeId,
    required this.authorName,
    required this.rating,
    required this.text,
  });

  @override
  List<Object?> get props => [placeId, authorName, rating, text];
}
