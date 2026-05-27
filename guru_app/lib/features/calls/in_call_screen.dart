import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hmssdk_flutter/hmssdk_flutter.dart';
import 'package:shared/shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InCallScreen extends ConsumerStatefulWidget {
  final String roomId;
  const InCallScreen({Key? key, required this.roomId}) : super(key: key);

  @override
  ConsumerState<InCallScreen> createState() => _InCallScreenState();
}

class _InCallScreenState extends ConsumerState<InCallScreen> implements HMSUpdateListener {
  late HMSSDK _hmsSdk;
  bool _isMicOn = true;
  bool _isCamOn = true;
  bool _isConnected = false;
  List<HMSPeer> _peers = [];
  DateTime? _startedAt;

  @override
  void initState() {
    super.initState();
    _initHMS();
  }

  Future<void> _initHMS() async {
    _hmsSdk = HMSSDK();
    await _hmsSdk.build();
    _hmsSdk.addUpdateListener(listener: this);
    
    // Parse query params (token, mic, cam) - for simplicity using GoRouter state isn't available here directly,
    // assuming we get token from provider or pass it via extra, but let's fetch it again to be safe.
    final user = ref.read(authServiceProvider).currentUser!;
    final token = await ref.read(callServiceProvider).fetchAuthToken(
        tokenServerUrl: 'http://10.0.2.2:3000', // Localhost for android emulator
        userId: user.id,
        role: user.role,
        roomId: widget.roomId,
    );

    HMSConfig config = HMSConfig(
      authToken: token,
      userName: user.name,
    );
    _hmsSdk.join(config: config);
  }

  void _endCall() async {
    await _hmsSdk.leave();
    final endedAt = DateTime.now();
    final user = ref.read(authServiceProvider).currentUser!;
    
    if (_startedAt != null) {
      final log = SessionLog(
        id: widget.roomId,
        memberId: user.id,
        trainerId: user.assignedTrainerId!,
        startedAt: _startedAt!,
        endedAt: endedAt,
        durationSec: endedAt.difference(_startedAt!).inSeconds,
      );
      ref.read(logServiceProvider).addLog(log);
    }
    
    if (mounted) {
      context.go('/');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session saved to your logs.')));
    }
  }

  @override
  void dispose() {
    _hmsSdk.removeUpdateListener(listener: this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConnected) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _peers.length,
                itemBuilder: (context, index) {
                  final peer = _peers[index];
                  return Container(
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12)),
                    child: Stack(
                      children: [
                        if (peer.videoTrack != null && !peer.videoTrack!.isMute)
                          HMSVideoView(track: peer.videoTrack as HMSVideoTrack)
                        else
                          Center(child: CircleAvatar(child: Text(peer.name[0]))),
                        Positioned(
                          bottom: 8, left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            color: Colors.black54,
                            child: Text(peer.name, style: const TextStyle(color: Colors.white)),
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black87,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(_isMicOn ? Icons.mic : Icons.mic_off, color: Colors.white),
                    onPressed: () {
                      _hmsSdk.toggleMicMuteState();
                      setState(() => _isMicOn = !_isMicOn);
                    },
                  ),
                  IconButton(
                    icon: Icon(_isCamOn ? Icons.videocam : Icons.videocam_off, color: Colors.white),
                    onPressed: () {
                      _hmsSdk.toggleCameraMuteState();
                      setState(() => _isCamOn = !_isCamOn);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
                    onPressed: () => _hmsSdk.switchCamera(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.call_end, color: Colors.red),
                    onPressed: _endCall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HMSUpdateListener overrides
  @override
  void onJoin({required HMSRoom room}) {
    setState(() {
      _isConnected = true;
      _startedAt = DateTime.now();
      _peers = room.peers ?? [];
    });
    AppLogger.info('RTC', 'Joined room: ${room.id}');
  }

  @override
  void onPeerUpdate({required HMSPeer peer, required HMSPeerUpdate update}) {
    setState(() {
      if (update == HMSPeerUpdate.peerJoined) {
        _peers.add(peer);
      } else if (update == HMSPeerUpdate.peerLeft) {
        _peers.removeWhere((p) => p.peerId == peer.peerId);
      }
    });
  }

  @override
  void onTrackUpdate({required HMSTrack track, required HMSTrackUpdate trackUpdate, required HMSPeer peer}) {
    setState(() {
      final index = _peers.indexWhere((p) => p.peerId == peer.peerId);
      if (index != -1) {
        if (track.kind == HMSTrackKind.kHMSTrackKindVideo) {
          // Force rebuild to show/hide video
        }
      }
    });
  }

  @override
  void onReconnecting() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reconnecting...')));
    AppLogger.info('RTC', 'Reconnecting');
  }

  @override
  void onReconnected() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reconnected!')));
    AppLogger.info('RTC', 'Reconnected');
  }

  @override
  void onError({required HMSException error}) {
    AppLogger.error('RTC', 'HMS Error', error.message);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${error.message}')));
  }

  // Other empty overrides
  @override void onAudioDeviceChanged({HMSAudioDevice? currentAudioDevice, List<HMSAudioDevice>? availableAudioDevice}) {}
  @override void onChangeTrackStateRequest({required HMSTrackChangeRequest hmsTrackChangeRequest}) {}
  @override void onHMSError({required HMSException error}) {}
  @override void onMessage({required HMSMessage message}) {}
  @override void onPeerListUpdate({required List<HMSPeer> addedPeers, required List<HMSPeer> removedPeers}) {}
  @override void onRoleChangeRequest({required HMSRoleChangeRequest roleChangeRequest}) {}
  @override void onRoomUpdate({required HMSRoom room, required HMSRoomUpdate update}) {}
  @override void onSessionStoreAvailable({HMSSessionStore? hmsSessionStore}) {}
  @override void onUpdateSpeakers({required List<HMSSpeaker> updateSpeakers}) {}
  @override void onRemovedFromRoom({required HMSPeerRemovedFromPeer hmsPeerRemovedFromPeer}) {}
}
