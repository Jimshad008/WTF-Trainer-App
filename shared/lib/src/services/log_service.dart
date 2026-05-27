import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';
import '../models/session_log.dart';

final logServiceProvider = Provider<LogService>((ref) => LogService());

class LogService {
  final _logController = StreamController<List<SessionLog>>.broadcast();
  List<SessionLog> _logs = [];

  Stream<List<SessionLog>> get logsStream => _logController.stream;

  Future<void> init() async {
    final box = await Hive.openBox('session_logs');
    final logs = box.get('logs', defaultValue: []);
    _logs = (logs as List).map((e) => SessionLog.fromJson(Map<String, dynamic>.from(e))).toList();
    _logController.add(_logs);
  }

  Future<void> addLog(SessionLog log) async {
    _logs.add(log);
    _logController.add(_logs);
    await _save();
  }

  Future<void> updateLog(SessionLog updatedLog) async {
    final index = _logs.indexWhere((l) => l.id == updatedLog.id);
    if (index != -1) {
      _logs[index] = updatedLog;
      _logController.add(_logs);
      await _save();
    }
  }

  Future<void> _save() async {
    final box = await Hive.openBox('session_logs');
    await box.put('logs', _logs.map((l) => l.toJson()).toList());
  }

  void dispose() {
    _logController.close();
  }
}
