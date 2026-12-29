import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/place_model.dart';
import '../model/place_review_model.dart';
import '../repotisory/places_repository.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  final List<String> _localDevFavorites = [];

  static const List<Place> _fallbackPlaces = [
    Place(
      id: 'sierra_manas',
      name: 'Sierra Coffee',
      description:
          'Популярная кофейня в центре Бишкека с обжаркой собственного зерна, выпечкой и удобными рабочими зонами.',
      photoUrl:
          'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=600',
      rating: 4.7,
      avgCheck: 350,
      address: 'пр. Манаса, 57/1',
      lat: 42.8746,
      lng: 74.5898,
      tags: ['quiet_work', 'with_friends', 'open_now'],
      isOpenNow: true,
    ),
    Place(
      id: 'cave_coffee',
      name: 'Cave Coffee',
      description:
          'Атмосферное место с оригинальным стильным интерьером, спешелти кофе и душевной атмосферой.',
      photoUrl:
          'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=600',
      rating: 4.8,
      avgCheck: 400,
      address: 'ул. Токтогула, 165',
      lat: 42.8732,
      lng: 74.5835,
      tags: ['quiet_work', 'open_now'],
      isOpenNow: true,
    ),
    Place(
      id: 'bellagio_coffee',
      name: 'Bellagio Coffee',
      description:
          'Уютная кофейня-ресторан на Эркиндике с вкусными завтраками, европейским меню и большой террасой.',
      photoUrl:
          'https://images.unsplash.com/photo-1559925393-8be0ec4767c8?w=600',
      rating: 4.6,
      avgCheck: 650,
      address: 'бульвар Эркиндик, 9',
      lat: 42.8689,
      lng: 74.6062,
      tags: ['with_friends', 'open_now'],
      isOpenNow: true,
    ),
    Place(
      id: 'adriano_coffee',
      name: 'Adriano Coffee',
      description:
          'Сеть кофеен с широким выбором кофе, чая, авторских напитков и свежих десертов.',
      photoUrl:
          'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600',
      rating: 4.5,
      avgCheck: 300,
      address: 'ул. Киевская, 93',
      lat: 42.8755,
      lng: 74.5954,
      tags: ['with_friends'],
      isOpenNow: false,
    ),
    Place(
      id: 'coffee_relax',
      name: 'Coffee Relax',
      description:
          'Спокойное место для продуктивной работы за ноутбуком на бульваре Эркиндик с быстрым Wi-Fi.',
      photoUrl:
          'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=600',
      rating: 4.4,
      avgCheck: 280,
      address: 'бульвар Эркиндик, 45',
      lat: 42.8741,
      lng: 74.6067,
      tags: ['quiet_work', 'open_now'],
      isOpenNow: true,
    ),
    Place(
      id: 'bubo_coffee',
      name: 'Bubo Coffee',
      description: 'Атмосферная кофейня с авторскими напитками и десертами.',
      address: 'ул. Токтогула, 93',
      photoUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=600',
      rating: 4.8,
      avgCheck: 400,
      lat: 42.8712,
      lng: 74.6025,
      tags: ['with_friends', 'open_now', 'С друзьями', 'Открыто сейчас'],
      isOpenNow: true,
    ),
    Place(
      id: 'cup_of_joy',
      name: 'Cup of Joy',
      description: 'Уютное место с хорошим выбором спешелти-кофе и выпечки.',
      address: 'ул. Раззакова, 19',
      photoUrl: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=600',
      rating: 4.7,
      avgCheck: 380,
      lat: 42.8735,
      lng: 74.6042,
      tags: ['quiet_work', 'open_now', 'Тихо поработать', 'Открыто сейчас'],
      isOpenNow: true,
    ),
    Place(
      id: 'vanilla_coffee',
      name: 'Vanilla Coffee',
      description: 'Небольшая спокойная кофейня в центре для утреннего кофе.',
      address: 'бул. Эркиндик, 48',
      photoUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600',
      rating: 4.6,
      avgCheck: 320,
      lat: 42.8728,
      lng: 74.6061,
      tags: ['quiet_work', 'Тихо поработать'],
      isOpenNow: true,
    ),
    Place(
      id: 'navigator_bistro',
      name: 'Navigator Bistro',
      description: 'Популярное бистро с завтраками весь день и кофе.',
      address: 'ул. Московская, 103',
      photoUrl: 'https://images.unsplash.com/photo-1559925393-8be0ec4767c8?w=600',
      rating: 4.7,
      avgCheck: 650,
      lat: 42.8689,
      lng: 74.6052,
      tags: ['with_friends', 'open_now', 'С друзьями', 'Открыто сейчас'],
      isOpenNow: true,
    ),
    Place(
      id: 'prego_cafe',
      name: 'Prego Cafe',
      description: 'Светлое место для обеда, десертов и долгих разговоров.',
      address: 'ул. Киевская, 132',
      photoUrl: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=600',
      rating: 4.5,
      avgCheck: 550,
      lat: 42.8748,
      lng: 74.5945,
      tags: ['with_friends', 'С друзьями'],
      isOpenNow: false,
    ),
    Place(
      id: 'erkindik_boulevard',
      name: 'Бульвар Эркиндик',
      description: 'Главная зелёная аллея для прогулок с кофе на вынос.',
      address: 'бул. Эркиндик',
      photoUrl: 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=600',
      rating: 4.9,
      avgCheck: 0,
      lat: 42.8715,
      lng: 74.6065,
      tags: ['with_friends', 'open_now', 'Прогулка', 'С друзьями', 'Открыто сейчас'],
      isOpenNow: true,
    ),
    Place(
      id: 'oak_park',
      name: 'Дубовый парк',
      description: 'Тихий исторический парк в самом центре города.',
      address: 'ул. Пушкина',
      photoUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=600',
      rating: 4.8,
      avgCheck: 0,
      lat: 42.8772,
      lng: 74.6075,
      tags: ['quiet_work', 'Прогулка', 'Тихо поработать'],
      isOpenNow: true,
    ),
    Place(
      id: 'yntymak_park',
      name: 'Парк Ынтымак',
      description: 'Современный парк на юге города с дорожками и кофейнями рядом.',
      address: 'ул. Токомбаева',
      photoUrl: 'https://images.unsplash.com/photo-1559925393-8be0ec4767c8?w=600',
      rating: 4.7,
      avgCheck: 0,
      lat: 42.8258,
      lng: 74.6021,
      tags: ['with_friends', 'open_now', 'Прогулка', 'С друзьями', 'Открыто сейчас'],
      isOpenNow: true,
    ),
    Place(
      id: 'kulikovsky_center',
      name: 'Куликовский (Центр)',
      description: 'Большой выбор десертов, свежей выпечки и кофе.',
      address: 'пр. Чуй, 155',
      photoUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600',
      rating: 4.6,
      avgCheck: 350,
      lat: 42.8762,
      lng: 74.5902,
      tags: ['with_friends', 'open_now', 'С друзьями', 'Открыто сейчас'],
      isOpenNow: true,
    ),
    Place(
      id: 'caramel_bistro',
      name: 'Карамель (Бистро)',
      description: 'Уютное городское кафе с завтраками и тёплой атмосферой.',
      address: 'ул. Боконбаева, 183',
      photoUrl: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=600',
      rating: 4.6,
      avgCheck: 480,
      lat: 42.8675,
      lng: 74.6012,
      tags: ['with_friends', 'open_now', 'С друзьями', 'Открыто сейчас'],
      isOpenNow: true,
    ),
  ];

  static final Map<String, List<PlaceReview>> _initialReviews = {
    'sierra_manas': [
      PlaceReview(
        id: 'r1',
        placeId: 'sierra_manas',
        authorName: 'Бакыт',
        rating: 5,
        text: 'Отличный флэт уайт и быстрый Wi-Fi для работы!',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      PlaceReview(
        id: 'r2',
        placeId: 'sierra_manas',
        authorName: 'Айсулуу',
        rating: 4,
        text: 'Вкусные десерты, но в обеденное время бывают очереди.',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ],
    'cave_coffee': [
      PlaceReview(
        id: 'r3',
        placeId: 'cave_coffee',
        authorName: 'Данияр',
        rating: 5,
        text: 'Атмосферный интерьер и приятная музыка.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      PlaceReview(
        id: 'r4',
        placeId: 'cave_coffee',
        authorName: 'Елена',
        rating: 5,
        text: 'Очень понравился авторский латте!',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ],
    'bellagio_coffee': [
      PlaceReview(
        id: 'r5',
        placeId: 'bellagio_coffee',
        authorName: 'Эмиль',
        rating: 5,
        text: 'Отличные завтраки и уютная терраса на Эркиндике.',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
      PlaceReview(
        id: 'r6',
        placeId: 'bellagio_coffee',
        authorName: 'Камилла',
        rating: 4,
        text: 'Хорошее обслуживание и паста.',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
    ],
    'adriano_coffee': [
      PlaceReview(
        id: 'r7',
        placeId: 'adriano_coffee',
        authorName: 'Тимур',
        rating: 4,
        text: 'Удобное расположение в центре.',
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
      ),
      PlaceReview(
        id: 'r8',
        placeId: 'adriano_coffee',
        authorName: 'Бегимай',
        rating: 5,
        text: 'Лучший чизкейк в городе!',
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
      ),
    ],
    'coffee_relax': [
      PlaceReview(
        id: 'r9',
        placeId: 'coffee_relax',
        authorName: 'Улан',
        rating: 4,
        text: 'Тихое место для работы с ноутбуком.',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      PlaceReview(
        id: 'r10',
        placeId: 'coffee_relax',
        authorName: 'Мария',
        rating: 5,
        text: 'Приветливый бариста и вкусный раф.',
        createdAt: DateTime.now().subtract(const Duration(days: 9)),
      ),
    ],
    'bubo_coffee': [
      PlaceReview(
        id: 'r11',
        placeId: 'bubo_coffee',
        authorName: 'Азамат',
        rating: 5,
        text: 'Отличный авторский раф!',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
    'cup_of_joy': [
      PlaceReview(
        id: 'r12',
        placeId: 'cup_of_joy',
        authorName: 'Айгерим',
        rating: 5,
        text: 'Очень уютно и вкусная выпечка.',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ],
  };

  @override
  Future<List<Place>> getPlaces() async {
    final client = _client;
    if (client != null) {
      try {
        final List<dynamic> response = await client
            .from('places')
            .select()
            .order('created_at', ascending: false);

        if (response.isNotEmpty) {
          return response
              .map((item) => Place.fromMap(
                  item as Map<String, dynamic>, item['id']?.toString() ?? ''))
              .toList();
        }
      } catch (_) {}
    }

    return _fallbackPlaces;
  }

  @override
  Future<Place?> getPlaceById(String id) async {
    final client = _client;
    if (client != null) {
      try {
        final response = await client
            .from('places')
            .select()
            .eq('id', id)
            .maybeSingle();

        if (response != null) {
          return Place.fromMap(response, id);
        }
      } catch (_) {}
    }

    return _fallbackPlaces.firstWhere(
      (p) => p.id == id,
      orElse: () => _fallbackPlaces.first,
    );
  }

  @override
  Future<List<String>> getUserFavorites(String uid) async {
    final client = _client;
    if (client != null) {
      try {
        final response = await client
            .from('users')
            .select('favorites')
            .eq('id', uid)
            .maybeSingle();

        if (response != null && response['favorites'] != null) {
          return List<String>.from(response['favorites'] as List);
        }
      } catch (_) {}
    }
    return List<String>.from(_localDevFavorites);
  }

  @override
  Future<void> toggleFavorite({
    required String uid,
    required String placeId,
    required bool isFavorite,
  }) async {
    if (isFavorite) {
      if (!_localDevFavorites.contains(placeId)) {
        _localDevFavorites.add(placeId);
      }
    } else {
      _localDevFavorites.remove(placeId);
    }

    final client = _client;
    if (client != null) {
      try {
        final res = await client
            .from('users')
            .select('favorites')
            .eq('id', uid)
            .maybeSingle();

        List<String> favs = [];
        if (res != null && res['favorites'] != null) {
          favs = List<String>.from(res['favorites'] as List);
        }

        if (isFavorite) {
          if (!favs.contains(placeId)) favs.add(placeId);
        } else {
          favs.remove(placeId);
        }

        await client.from('users').upsert({
          'id': uid,
          'favorites': favs,
        });
      } catch (_) {}
    }
  }

  @override
  Future<List<PlaceReview>> getReviews(String placeId) async {
    final client = _client;
    if (client != null) {
      try {
        final List<dynamic> response = await client
            .from('reviews')
            .select()
            .eq('place_id', placeId)
            .order('created_at', ascending: false);

        if (response.isNotEmpty) {
          return response
              .map((item) => PlaceReview.fromMap(
                  item as Map<String, dynamic>,
                  defaultPlaceId: placeId))
              .toList();
        }
      } catch (_) {}
    }

    return _initialReviews[placeId] ?? [];
  }

  @override
  Future<void> addReview({
    required String placeId,
    required String authorName,
    required int rating,
    required String text,
    String? userToken,
  }) async {
    final client = _client;
    if (client != null) {
      try {
        final userId = client.auth.currentUser?.id;
        final Map<String, dynamic> reviewData = {
          'place_id': placeId,
          'author_name': authorName,
          'rating': rating,
          'text': text,
        };
        if (userId != null) {
          reviewData['user_id'] = userId;
        }
        await client.from('reviews').insert(reviewData);
      } catch (_) {}
    }
  }
}
