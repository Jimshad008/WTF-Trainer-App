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
                title: Text(log.startedAt.toScheduleFormat()),
                subtitle: Text('Duration: ${log.durationSec.toDurationString()}'),
                trailing: log.rating != null ? Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.star, color: Colors.orange, size: 16),
                  Text('${log.rating}'),
                ]) : null,
              );
            },
          );
        },
      ),
    );
  }
}
