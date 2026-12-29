import 'package:equatable/equatable.dart';

class Place extends Equatable {
  final String id;
  final String name;
  final String description;
  final String photoUrl;
  final double rating;
  final int avgCheck;
  final String address;
  final double lat;
  final double lng;
  final List<String> tags;
  final bool isOpenNow;

  const Place({
    required this.id,
    required this.name,
    required this.description,
    required this.photoUrl,
    required this.rating,
    required this.avgCheck,
    required this.address,
    required this.lat,
    required this.lng,
    required this.tags,
    required this.isOpenNow,
  });

  factory Place.fromMap(Map<String, dynamic> map, String id) {
    var rawTags = map['tags'];
    List<String> parsedTags = [];
    if (rawTags is List) {
      parsedTags = List<String>.from(rawTags);
    } else if (rawTags is String && rawTags.isNotEmpty) {
      parsedTags = rawTags.split(',').map((e) => e.trim()).toList();
    }

    return Place(
      id: map['id']?.toString() ?? id,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      photoUrl: (map['photo_url'] ?? map['photoUrl']) as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      avgCheck: (map['avg_check'] ?? map['avgCheck'] as num?)?.toInt() ?? 0,
      address: map['address'] as String? ?? '',
      lat: (map['lat'] as num?)?.toDouble() ?? 42.8746,
      lng: (map['lng'] as num?)?.toDouble() ?? 74.5898,
      tags: parsedTags,
      isOpenNow: (map['is_open_now'] ?? map['isOpenNow'] ?? map['is_open'] ?? true) as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'photo_url': photoUrl,
      'rating': rating,
      'avg_check': avgCheck,
      'address': address,
      'lat': lat,
      'lng': lng,
      'tags': tags,
      'is_open_now': isOpenNow,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        photoUrl,
        rating,
        avgCheck,
        address,
        lat,
        lng,
        tags,
        isOpenNow,
      ];
}
