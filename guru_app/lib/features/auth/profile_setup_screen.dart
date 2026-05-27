import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController(text: 'DK');
  final _formKey = GlobalKey<FormState>();

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final user = User(
        id: const Uuid().v4(),
        role: 'member',
        name: _nameController.text,
        email: 'dk@example.com',
        assignedTrainerId: 'trainer_aarav_123', // Seeded trainer
      );
      
      await ref.read(authServiceProvider).loginAs(user);
      AppLogger.info('AUTH', 'User created: ${user.name}');
      if (mounted) context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup Profile')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, size: 48, color: Colors.white),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Your Name',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.notEmpty,
              ),
              const SizedBox(height: 24),
              const Text('Assigned Trainer: Aarav (Lead Trainer)', style: TextStyle(color: Colors.black54)),
              const Spacer(),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Complete Setup'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
