import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';
import '../models/message.dart';

final chatServiceProvider = Provider<ChatService>((ref) => ChatService());

class ChatService {
  final _messageController = StreamController<List<Message>>.broadcast();
  List<Message> _messages = [];

  Stream<List<Message>> get messagesStream => _messageController.stream;

  Future<void> init() async {
    final box = await Hive.openBox('chat');
    final msgs = box.get('messages', defaultValue: []);
    _messages = (msgs as List).map((e) => Message.fromJson(Map<String, dynamic>.from(e))).toList();
    _messageController.add(_messages);
  }

  Future<void> sendMessage(Message message) async {
    // Add to local state
    _messages.add(message);
    _messageController.add(_messages);
    await _save();

    // Simulate network delay and response
    Future.delayed(const Duration(milliseconds: 600), () async {
      final index = _messages.indexWhere((m) => m.id == message.id);
      if (index != -1) {
        _messages[index] = Message(
          id: message.id,
          chatId: message.chatId,
          senderId: message.senderId,
          receiverId: message.receiverId,
          text: message.text,
          createdAt: message.createdAt,
          status: 'sent',
        );
        _messageController.add(_messages);
        await _save();
      }
    });
  }

  Future<void> markAsRead(String messageId) async {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      _messages[index] = Message(
        id: _messages[index].id,
        chatId: _messages[index].chatId,
        senderId: _messages[index].senderId,
        receiverId: _messages[index].receiverId,
        text: _messages[index].text,
        createdAt: _messages[index].createdAt,
        status: 'read',
      );
      _messageController.add(_messages);
      await _save();
    }
  }

  Future<void> _save() async {
    final box = await Hive.openBox('chat');
    await box.put('messages', _messages.map((m) => m.toJson()).toList());
  }

  void dispose() {
    _messageController.close();
  }
}
