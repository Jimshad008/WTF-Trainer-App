import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Call Requests')),
      body: StreamBuilder<List<CallRequest>>(
        stream: ref.watch(callServiceProvider).callRequestsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data ?? [];
          final pending = requests.where((r) => r.status == 'pending').toList();

          if (pending.isEmpty) {
            return const EmptyState(message: 'No data found');
          }

          return ListView.builder(
            itemCount: pending.length,
            itemBuilder: (context, index) {
              final req = pending[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('DK (Member)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(req.scheduledFor.toScheduleFormat()),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Note: ${req.note}', style: const TextStyle(color: Colors.black54)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              ref.read(callServiceProvider).updateRequestStatus(req.id, 'declined');
                            },
                            child: const Text('Decline'),
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              ref.read(callServiceProvider).updateRequestStatus(req.id, 'approved');
                              // Create room meta
                              final roomId = const Uuid().v4();
                              ref.read(callServiceProvider).createRoomMeta(RoomMeta(
                                id: const Uuid().v4(),
                                callRequestId: req.id,
                                hmsRoomId: roomId,
                              ));
                              // Send system message
                              ref.read(chatServiceProvider).sendMessage(Message(
                                id: const Uuid().v4(),
                                chatId: 'aarav_chat',
                                senderId: ref.read(authServiceProvider).currentUser!.id,
                                receiverId: req.memberId,
                                text: 'Call approved for ${req.scheduledFor.toScheduleFormat()}',
                                createdAt: DateTime.now(),
                                status: 'sent',
                              ));
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Call approved')));
                            },
                            child: const Text('Approve'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => context.push('/pre-join/${req.id}'), // Dummy room ID for dev
                            child: const Text('Join Now'),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
