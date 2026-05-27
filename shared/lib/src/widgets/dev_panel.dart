import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_logger.dart';

class DevPanel extends StatelessWidget {
  const DevPanel({Key? key}) : super(key: key);

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const DevPanel(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Developer Panel', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const Divider(),
          const Text('Environment', style: TextStyle(fontWeight: FontWeight.bold)),
          const Text('HMS_APP_ID: ***masked***'),
          const Text('HMS_APP_SECRET: ***masked***'),
          const SizedBox(height: 16),
          const Text('Recent Logs', style: TextStyle(fontWeight: FontWeight.bold)),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: AppLogger.logs.length,
              itemBuilder: (context, index) {
                final log = AppLogger.logs.reversed.toList()[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: SelectableText(
                    log,
                    style: TextStyle(
                      fontSize: 12,
                      color: log.startsWith('[ERROR]') ? Colors.red : Colors.black87,
                      fontFamily: 'monospace',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

void showDevPanel(BuildContext context) {
  DevPanel.show(context);
}
