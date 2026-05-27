import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Sessions')),
      body: StreamBuilder<List<SessionLog>>(
        stream: ref.watch(logServiceProvider).logsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final logs = snapshot.data ?? [];
          if (logs.isEmpty) {
            return const EmptyState(
              message: 'No data found',
            );
          }
          logs.sort((a, b) => b.startedAt.compareTo(a.startedAt));

          return ListView.builder(
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              return ListTile(
                title: Text('Session with DK (${log.startedAt.toScheduleFormat()})'),
                subtitle: Text('Duration: ${log.durationSec.toDurationString()}'),
                trailing: IconButton(
                  icon: const Icon(Icons.note_add),
                  onPressed: () {
                    // Show note modal
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Add Notes'),
                        content: const TextField(
                          decoration: InputDecoration(hintText: 'Notes for member...'),
                          maxLines: 3,
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
