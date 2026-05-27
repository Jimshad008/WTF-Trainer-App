import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/call_request.dart';
import '../models/room_meta.dart';

final callServiceProvider = Provider<CallService>((ref) => CallService());

class CallService {
  final _callRequestController = StreamController<List<CallRequest>>.broadcast();
  List<CallRequest> _requests = [];
  
  final _roomMetaController = StreamController<List<RoomMeta>>.broadcast();
  List<RoomMeta> _rooms = [];

  Stream<List<CallRequest>> get callRequestsStream => _callRequestController.stream;
  Stream<List<RoomMeta>> get roomsStream => _roomMetaController.stream;

  Future<void> init() async {
    final reqBox = await Hive.openBox('call_requests');
    final reqs = reqBox.get('requests', defaultValue: []);
    _requests = (reqs as List).map((e) => CallRequest.fromJson(Map<String, dynamic>.from(e))).toList();
    _callRequestController.add(_requests);

    final roomBox = await Hive.openBox('room_meta');
    final rms = roomBox.get('rooms', defaultValue: []);
    _rooms = (rms as List).map((e) => RoomMeta.fromJson(Map<String, dynamic>.from(e))).toList();
    _roomMetaController.add(_rooms);
  }

  Future<void> createRequest(CallRequest request) async {
    _requests.add(request);
    _callRequestController.add(_requests);
    await _saveRequests();
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = CallRequest(
        id: _requests[index].id,
        memberId: _requests[index].memberId,
        trainerId: _requests[index].trainerId,
        requestedAt: _requests[index].requestedAt,
        scheduledFor: _requests[index].scheduledFor,
        note: _requests[index].note,
        status: status,
      );
      _callRequestController.add(_requests);
      await _saveRequests();
    }
  }

  Future<void> createRoomMeta(RoomMeta roomMeta) async {
    _rooms.add(roomMeta);
    _roomMetaController.add(_rooms);
    await _saveRooms();
  }

  Future<String> fetchAuthToken({
    required String tokenServerUrl,
    required String userId,
    required String role,
    required String roomId,
  }) async {
    final response = await http.get(Uri.parse(
        '$tokenServerUrl/token?userId=$userId&role=$role&roomId=$roomId'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['token'];
    } else {
      throw Exception('Failed to load token: ${response.body}');
    }
  }

  Future<void> _saveRequests() async {
    final box = await Hive.openBox('call_requests');
    await box.put('requests', _requests.map((r) => r.toJson()).toList());
  }

  Future<void> _saveRooms() async {
    final box = await Hive.openBox('room_meta');
    await box.put('rooms', _rooms.map((r) => r.toJson()).toList());
  }

  void dispose() {
    _callRequestController.close();
    _roomMetaController.close();
  }
}
