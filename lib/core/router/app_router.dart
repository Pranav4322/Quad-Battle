import 'package:go_router/go_router.dart';
import '../../features/home/home_screen.dart';
import '../../shared/widgets/placeholder_screen.dart';
import '../../features/play/play_screen.dart';
import '../../features/game/game_screen.dart';
import '../../features/settings/settings_screen.dart';

/// All route paths in one place so we never hard-code strings elsewhere.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String play = '/play';
  static const String multiplayer = '/multiplayer';
  static const String online = '/online';
  static const String createRoom = '/create-room';
  static const String themes = '/themes';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String leaderboard = '/leaderboard';
  static const String game = '/game';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
          
      path: AppRoutes.play,
      builder: (context, state) => const PlayScreen(),
    
    ),
    GoRoute(
      path: AppRoutes.multiplayer,
      builder: (context, state) =>
          const PlaceholderScreen(title: 'Multiplayer'),
    ),
    GoRoute(
      path: AppRoutes.online,
      builder: (context, state) =>
          const PlaceholderScreen(title: 'Online Lobby'),
    ),
    GoRoute(
      path: AppRoutes.createRoom,
      builder: (context, state) =>
          const PlaceholderScreen(title: 'Create Room'),
    ),
    GoRoute(
      path: AppRoutes.themes,
      builder: (context, state) =>
          const PlaceholderScreen(title: 'Themes & Backgrounds'),
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const PlaceholderScreen(title: 'Profile'),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
       GoRoute(
      path: AppRoutes.game,
      builder: (context, state) => const GameScreen(),
   
    ),
        GoRoute(
      path: AppRoutes.leaderboard,
      builder: (context, state) =>
          const PlaceholderScreen(title: 'Leaderboard'),
    ),
  ],
);