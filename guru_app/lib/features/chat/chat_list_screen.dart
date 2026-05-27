import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: StreamBuilder<List<Message>>(
        stream: ref.watch(chatServiceProvider).messagesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final messages = snapshot.data ?? [];
          if (messages.isEmpty) {
            return EmptyState(
              message: 'No data found',
              ctaText: 'Say hi',
              onCtaPressed: () => context.push('/chat/aarav_chat'),
            );
          }

          final lastMessage = messages.last;
          return ListView(
            children: [
              ListTile(
                leading: const CircleAvatar(child: Text('A')),
                title: const Text('Aarav (Lead Trainer)'),
                subtitle: Text(lastMessage.text, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Text(lastMessage.createdAt.toChatTime(), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                onTap: () => context.push('/chat/aarav_chat'),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/chat/aarav_chat'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
