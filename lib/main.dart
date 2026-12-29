import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/engine_config.dart';
import 'core/localization/language_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'feature/Home/block/places_bloc.dart';
import 'feature/Home/repotisory/places_repository.dart';
import 'feature/Home/repotisory_impl/places_repository_impl.dart';
import 'feature/auth/block/auth_bloc.dart';
import 'feature/auth/block/auth_event.dart';
import 'feature/auth/repotisory/auth_repository.dart';
import 'feature/auth/repotisory_impl/auth_repository_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase.initializeApp warning/info: $e');
  }

  try {
    await Supabase.initialize(
      url: EngineConfig.supabaseUrl,
      publishableKey: EngineConfig.supabaseAnonKey,
    );
  } catch (e) {
    debugPrint('Supabase initialize error: $e');
  }

  final authRepository = AuthRepositoryImpl();
  final placesRepository = PlacesRepositoryImpl();
  runApp(MyApp(
    authRepository: authRepository,
    placesRepository: placesRepository,
  ));
}

class MyApp extends StatefulWidget {
  final AuthRepository authRepository;
  final PlacesRepository placesRepository;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.placesRepository,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthBloc _authBloc;
  late final PlacesBloc _placesBloc;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(authRepository: widget.authRepository)
      ..add(AuthCheckRequested());
    _placesBloc = PlacesBloc(placesRepository: widget.placesRepository);
    _appRouter = AppRouter(_authBloc);
  }

  @override
  void dispose() {
    _authBloc.close();
    _placesBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(
          value: widget.authRepository,
        ),
        RepositoryProvider<PlacesRepository>.value(
          value: widget.placesRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(
            value: _authBloc,
          ),
          BlocProvider<PlacesBloc>.value(
            value: _placesBloc,
          ),
          BlocProvider<LanguageCubit>(
            create: (_) => LanguageCubit(),
          ),
        ],
        child: MaterialApp.router(
          title: 'Bishkek Guide',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.background,
            primaryColor: AppColors.primary,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              primary: AppColors.primary,
              surface: AppColors.cardWhite,
              brightness: Brightness.light,
            ),
            textTheme: GoogleFonts.interTextTheme(
              ThemeData.light().textTheme,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: AppColors.background,
              elevation: 0,
              titleTextStyle: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
              iconTheme: const IconThemeData(color: AppColors.textDark),
            ),
          ),
          routerConfig: _appRouter.router,
        ),
      ),
    );
  }
}
