import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared/shared.dart';

import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';
import 'features/chat/chat_list_screen.dart';
import 'features/chat/conversation_screen.dart';
import 'features/requests/requests_screen.dart';
import 'features/calls/pre_join_screen.dart';
import 'features/calls/in_call_screen.dart';
import 'features/sessions/sessions_screen.dart';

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
      child: const TrainerApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final authService = ProviderScope.containerOf(context).read(authServiceProvider);
    if (authService.currentUser == null) {
      if (state.matchedLocation != '/login') {
        return '/login';
      }
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const HomeScreen();
      },
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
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
      path: '/requests',
      builder: (context, state) => const RequestsScreen(),
    ),
    GoRoute(
      path: '/sessions',
      builder: (context, state) => const SessionsScreen(),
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

class TrainerApp extends StatelessWidget {
  const TrainerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Trainer App',
      theme: AppTheme.trainerTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
