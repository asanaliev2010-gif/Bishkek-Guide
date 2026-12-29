import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../feature/Home/screen/home_screen.dart';
import '../../feature/Home/screen/map_screen.dart';
import '../../feature/Home/screen/place_details_screen.dart';
import '../../feature/Home/screen/search_screen.dart';
import '../../feature/auth/block/auth_bloc.dart';
import '../../feature/auth/block/auth_state.dart';
import '../../feature/auth/screen/forgot_password_screen.dart';
import '../../feature/auth/screen/login_screen.dart';
import '../../feature/auth/screen/sign_up_screen.dart';
import '../../feature/auth/screen/splash_screen.dart';
import '../../feature/auth/screen/welcome_screen.dart';
import '../../feature/profile/screen/profile_screen.dart';
import '../../feature/wishlist/screen/wishlist_screen.dart';
import 'scaffold_with_nested_navigation.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen(
      (_) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  final AuthBloc authBloc;

  AppRouter(this.authBloc);

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final location = state.matchedLocation;

      final isSplash = location == '/splash';
      final isWelcome = location == '/welcome';
      final isLoggingIn = location == '/login';
      final isSigningUp = location == '/sign-up';
      final isForgotPassword = location == '/forgot-password';

      final isAuthRoute =
          isWelcome || isLoggingIn || isSigningUp || isForgotPassword;

      if (authState is AuthInitial) {
        return '/splash';
      }

      final isAuthenticated = authState is Authenticated;

      if (!isAuthenticated) {
        if (isAuthRoute) return null;
        return '/welcome';
      }

      // Logged in
      if (isAuthRoute || isSplash) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // StatefulShellRoute with Bottom Navigation Bar
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNestedNavigation(
            navigationShell: navigationShell,
          );
        },
        branches: [
          // Tab 1: Home / Feed
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Tab 2: Search
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          // Tab 3: Map
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (context, state) => const MapScreen(),
              ),
            ],
          ),
          // Tab 4: Wishlist / Favorites
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wishlist',
                builder: (context, state) => const WishlistScreen(),
              ),
            ],
          ),
          // Tab 5: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Place Details screen
      GoRoute(
        path: '/places/:id',
        builder: (context, state) {
          final placeId = state.pathParameters['id'] ?? '';
          return PlaceDetailsScreen(placeId: placeId);
        },
      ),
    ],
  );
}
