import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({Key? key}) : super(key: key);

  void _login(BuildContext context, WidgetRef ref) async {
    final user = User(
      id: 'trainer_aarav_123',
      role: 'trainer',
      name: 'Aarav (Lead Trainer)',
      email: 'aarav@example.com',
    );
    await ref.read(authServiceProvider).loginAs(user);
    AppLogger.info('AUTH', 'Trainer logged in');
    if (context.mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.sports, size: 100, color: Color(0xFFE50914)),
              const SizedBox(height: 32),
              const Text(
                'Trainer Portal',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => _login(context, ref),
                child: const Text('Login as Aarav (Seed Profile)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
