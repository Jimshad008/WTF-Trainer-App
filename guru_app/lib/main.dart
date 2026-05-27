import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared/shared.dart';

import 'features/auth/onboarding_screen.dart';
import 'features/auth/profile_setup_screen.dart';
import 'features/home/home_screen.dart';
import 'features/chat/chat_list_screen.dart';
import 'features/chat/conversation_screen.dart';
import 'features/schedule/schedule_screen.dart';
import 'features/calls/pre_join_screen.dart';
import 'features/calls/in_call_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final container = ProviderContainer();
  await container.read(authServiceProvider).init();
  await container.read(chatServiceProvider).init();
  await container.read(callServiceProvider).init();
  await container.read(logServiceProvider).init();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const GuruApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) {
        final authService = ProviderScope.containerOf(context).read(authServiceProvider);
        if (authService.currentUser == null) {
          return const OnboardingScreen();
        }
        return const HomeScreen();
      },
    ),
    GoRoute(
      path: '/setup',
      builder: (context, state) => const ProfileSetupScreen(),
    ),
    GoRoute(
      path: '/chat',
      builder: (context, state) => const ChatListScreen(),
    ),
    GoRoute(
      path: '/chat/:id',
      builder: (context, state) => ConversationScreen(chatId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/schedule',
      builder: (context, state) => const ScheduleScreen(),
    ),
    GoRoute(
      path: '/pre-join/:roomId',
      builder: (context, state) => PreJoinScreen(roomId: state.pathParameters['roomId']!),
    ),
    GoRoute(
      path: '/in-call/:roomId',
      builder: (context, state) => InCallScreen(roomId: state.pathParameters['roomId']!),
    ),
  ],
);

class GuruApp extends StatelessWidget {
  const GuruApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Guru App',
      theme: AppTheme.guruTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
