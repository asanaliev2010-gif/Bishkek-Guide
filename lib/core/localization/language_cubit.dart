import 'package:flutter_bloc/flutter_bloc.dart';

class LanguageCubit extends Cubit<String> {
  LanguageCubit() : super('ru'); // Default to Russian

  void setLanguage(String langCode) {
    if (langCode == 'ru' || langCode == 'en' || langCode == 'ky') {
      emit(langCode);
    }
  }
}
