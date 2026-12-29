import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/user_model.dart';
import '../repotisory/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  SupabaseClient get _client => Supabase.instance.client;

  @override
  Stream<UserModel?> get authStateChanges {
    try {
      return _client.auth.onAuthStateChange.asyncMap((event) async {
        final session = event.session;
        final user = session?.user;
        if (user == null) return null;
        return await getUserProfile(user.id) ??
            UserModel(
              uid: user.id,
              email: user.email ?? '',
              displayName: user.userMetadata?['display_name'] ??
                  user.userMetadata?['name'] ??
                  '',
              favorites: const [],
            );
      });
    } catch (_) {
      return Stream.value(null);
    }
  }

  @override
  UserModel? get currentUser {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;
      return UserModel(
        uid: user.id,
        email: user.email ?? '',
        displayName: user.userMetadata?['display_name'] ??
            user.userMetadata?['name'] ??
            '',
        favorites: const [],
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final cleanEmail = email.trim();
    final cleanName = displayName?.trim() ?? '';

    try {
      final response = await _client.auth.signUp(
        email: cleanEmail,
        password: password,
        data: {'display_name': cleanName},
      );

      final user = response.user;
      if (user == null) {
        throw Exception('Не удалось создать пользователя');
      }

      try {
        await _client.from('users').upsert({
          'id': user.id,
          'email': cleanEmail,
          'display_name': cleanName,
          'favorites': <String>[],
        });
      } catch (_) {}

      return UserModel(
        uid: user.id,
        email: cleanEmail,
        displayName: cleanName,
        favorites: const [],
        createdAt: DateTime.now(),
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw Exception('Ошибка регистрации: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();

    try {
      final response = await _client.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('Не удалось войти в систему');
      }

      final profile = await getUserProfile(user.id);
      if (profile != null) {
        return profile;
      }

      final name = user.userMetadata?['display_name'] ??
          user.userMetadata?['name'] ??
          '';

      return UserModel(
        uid: user.id,
        email: user.email ?? cleanEmail,
        displayName: name,
        favorites: const [],
        createdAt: DateTime.now(),
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw Exception('Ошибка входа: ${e.toString()}');
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } on AuthException {
      rethrow;
    } catch (e) {
      throw Exception('Ошибка сброса пароля: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (_) {}
  }

  @override
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final data = await _client
          .from('users')
          .select()
          .eq('id', uid)
          .maybeSingle();

      if (data != null) {
        return UserModel(
          uid: uid,
          email: data['email'] as String? ?? '',
          displayName: data['display_name'] as String? ?? '',
          favorites: List<String>.from(data['favorites'] as List? ?? []),
          createdAt: data['created_at'] != null
              ? DateTime.tryParse(data['created_at'].toString())
              : null,
        );
      }
    } catch (_) {}
    return currentUser;
  }
}
