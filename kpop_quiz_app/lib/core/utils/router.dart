import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/quiz/screens/quiz_screen.dart';
import '../../features/quiz/screens/quiz_result_screen.dart';
import '../../features/guess_song/screens/guess_song_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/ranking/screens/ranking_screen.dart';
import '../../features/premium/screens/premium_screen.dart';
import '../../data/services/supabase_service.dart';

/// Configuração de rotas do aplicativo
final router = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) {
    final isLoggedIn = SupabaseService.isAuthenticated;
    final isAuthRoute = state.matchedLocation == '/login' || 
                        state.matchedLocation == '/register';
    
    // Se não está logado e não está em rota de auth, redireciona para login
    // Por enquanto, permitimos acesso sem login para facilitar testes
    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/quiz',
      name: 'quiz',
      builder: (context, state) {
        final categoryId = state.uri.queryParameters['categoryId'];
        final difficulty = state.uri.queryParameters['difficulty'];
        return QuizScreen(
          categoryId: categoryId,
          difficulty: difficulty,
        );
      },
    ),
    GoRoute(
      path: '/quiz-result',
      name: 'quiz-result',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return QuizResultScreen(
          score: extra?['score'] ?? 0,
          correctAnswers: extra?['correctAnswers'] ?? 0,
          totalQuestions: extra?['totalQuestions'] ?? 0,
        );
      },
    ),
    GoRoute(
      path: '/guess-song',
      name: 'guess-song',
      builder: (context, state) => const GuessSongScreen(),
    ),
    GoRoute(
      path: '/profile',
      name: 'profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/ranking',
      name: 'ranking',
      builder: (context, state) => const RankingScreen(),
    ),
    GoRoute(
      path: '/premium',
      name: 'premium',
      builder: (context, state) => const PremiumScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Página não encontrada: ${state.error}'),
    ),
  ),
);


