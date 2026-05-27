import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('Message Serialization', () {
    test('toJson and fromJson work correctly', () {
      final now = DateTime.now();
      final msg = Message(
        id: 'msg_1',
        chatId: 'chat_1',
        senderId: 'user_1',
        receiverId: 'user_2',
        text: 'Hello World',
        createdAt: now,
        status: 'sent',
      );

      final json = msg.toJson();
      expect(json['id'], 'msg_1');
      expect(json['text'], 'Hello World');

      final newMsg = Message.fromJson(json);
      expect(newMsg.id, 'msg_1');
      expect(newMsg.text, 'Hello World');
      expect(newMsg.createdAt.toIso8601String(), now.toIso8601String());
    });
  });

  group('Log Duration Calculation', () {
    test('Calculates duration between start and end times', () {
      final start = DateTime(2026, 5, 22, 10, 0, 0);
      final end = DateTime(2026, 5, 22, 10, 30, 15);
      
      final log = SessionLog(
        id: 'log_1',
        memberId: 'm1',
        trainerId: 't1',
        startedAt: start,
        endedAt: end,
        durationSec: end.difference(start).inSeconds,
      );

      expect(log.durationSec, 1815); // 30 mins * 60 + 15 secs
      expect(log.durationSec.toDurationString(), '30:15');
    });
  });

  group('Scheduler Validation', () {
    test('Validators.futureDate returns error for past dates', () {
      final pastDate = DateTime.now().subtract(const Duration(days: 1));
      final error = Validators.futureDate(pastDate);
      expect(error, 'Please select a future date and time');
    });

    test('Validators.futureDate returns null for future dates', () {
      final futureDate = DateTime.now().add(const Duration(days: 1));
      final error = Validators.futureDate(futureDate);
      expect(error, isNull);
    });
  });
}
