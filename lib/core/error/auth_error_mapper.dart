import 'package:supabase_flutter/supabase_flutter.dart';

class AuthErrorMapper {
  static String mapAuthException(Object error) {
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials') || msg.contains('invalid credentials') || msg.contains('invalid grant')) {
        return 'Неверный email или пароль.';
      }
      if (msg.contains('already registered') || msg.contains('already exists') || msg.contains('user already registered')) {
        return 'Пользователь с таким email уже зарегистрирован.';
      }
      if (msg.contains('password') && (msg.contains('6') || msg.contains('characters'))) {
        return 'Пароль должен содержать минимум 6 символов.';
      }
      return error.message;
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
