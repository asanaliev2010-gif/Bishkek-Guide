import 'package:equatable/equatable.dart';

class PlaceReview extends Equatable {
  final String id;
  final String placeId;
  final String authorName;
  final int rating;
  final String text;
  final DateTime createdAt;

  const PlaceReview({
    required this.id,
    required this.placeId,
    required this.authorName,
    required this.rating,
    required this.text,
    required this.createdAt,
  });

  factory PlaceReview.fromMap(Map<String, dynamic> map, {String? defaultPlaceId}) {
    return PlaceReview(
      id: map['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      placeId: (map['place_id'] ?? map['placeId'] ?? defaultPlaceId) as String? ?? '',
      authorName: (map['author_name'] ?? map['authorName'] ?? 'Пользователь') as String,
      rating: (map['rating'] as num?)?.toInt() ?? 5,
      text: (map['text'] ?? map['content'] ?? '') as String,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'place_id': placeId,
      'author_name': authorName,
      'rating': rating,
      'text': text,
    };
  }

  @override
  List<Object?> get props => [id, placeId, authorName, rating, text, createdAt];
}
