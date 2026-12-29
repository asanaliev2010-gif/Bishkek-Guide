import '../model/place_model.dart';
import '../model/place_review_model.dart';

abstract class PlacesRepository {
  Future<List<Place>> getPlaces();
  Future<Place?> getPlaceById(String id);
  Future<List<String>> getUserFavorites(String uid);
  Future<void> toggleFavorite({
    required String uid,
    required String placeId,
    required bool isFavorite,
  });
  Future<List<PlaceReview>> getReviews(String placeId);
  Future<void> addReview({
    required String placeId,
    required String authorName,
    required int rating,
    required String text,
    String? userToken,
  });
}
