import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authServiceProvider).currentUser;

    return Scaffold(
      appBar: RoleAppBar(
        title: 'Home',
        role: 'Member',
        name: user?.name ?? 'DK',
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => showDevPanel(context),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCard(
              context,
              title: 'Chat with Trainer',
              subtitle: 'Message Aarav anytime',
              icon: Icons.chat_bubble_outline,
              onTap: () => context.push('/chat'),
            ),
            _buildCard(
              context,
              title: 'Schedule Call',
              subtitle: 'Book a 1-on-1 video session',
              icon: Icons.calendar_today,
              onTap: () => context.push('/schedule'),
            ),
            _buildCard(
              context,
              title: 'My Sessions',
              subtitle: 'View past logs and insights',
              icon: Icons.history,
              onTap: () {}, // TODO: Sessions
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required VoidCallback onTap}) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
          child: Icon(icon, color: Theme.of(context).primaryColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
