import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'features/onboarding/onboarding_screen.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/auth/sign_up_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/verify_email_screen.dart';

import 'features/home/home_screen.dart';
import 'features/home/activity_screen.dart';
import 'features/home/profile_screen.dart';
import 'features/cars/index.dart'; 


/// Minimal replacement for GoRouterRefreshStream to avoid version issues.
class _StreamRefreshListenable extends ChangeNotifier {
  late final StreamSubscription _sub;
  _StreamRefreshListenable(Stream stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding',

    // Rebuild routes when auth state changes
    refreshListenable:
        _StreamRefreshListenable(FirebaseAuth.instance.authStateChanges()),

    // Guards
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final path = state.uri.path;

      const publicPaths = {
        '/onboarding',
        '/signin',
        '/signup',
        '/forgot',
      };

      final isPublic = publicPaths.contains(path);
      final verifying = path == '/verify';

      if (user == null && !isPublic) return '/signin';
      if (user != null && !user.emailVerified && !verifying) return '/verify';
      if (user != null && user.emailVerified && isPublic) return '/home';

      return null;
    },

    routes: [
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/signin', builder: (_, __) => const SignInScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SignUpScreen()),
      GoRoute(path: '/forgot', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/verify', builder: (_, __) => const VerifyEmailScreen()),

      // Home area
      GoRoute(path: '/cars', builder: (_, __) => const CarsScreen()),
      GoRoute(path: '/activity', builder: (_, __) => const ActivityScreen()),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    ],
  );
});
