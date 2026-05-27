import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hmssdk_flutter/hmssdk_flutter.dart';
import 'package:shared/shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PreJoinScreen extends ConsumerStatefulWidget {
  final String roomId;
  const PreJoinScreen({Key? key, required this.roomId}) : super(key: key);

  @override
  ConsumerState<PreJoinScreen> createState() => _PreJoinScreenState();
}

class _PreJoinScreenState extends ConsumerState<PreJoinScreen> {
  bool _isMicOn = true;
  bool _isCamOn = true;
  bool _isLoading = false;

  void _joinCall() async {
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authServiceProvider).currentUser!;
      final token = await ref.read(callServiceProvider).fetchAuthToken(
        tokenServerUrl: 'http://localhost:3000', // NOTE: use actual local IP for emulator e.g. 10.0.2.2
        userId: user.id,
        role: user.role, // member
        roomId: widget.roomId,
      );

      // We don't initialize HMS here, we pass token to InCallScreen
      AppLogger.info('RTC', 'Token fetched successfully');
      if (mounted) context.pushReplacement('/in-call/${widget.roomId}?token=$token&mic=$_isMicOn&cam=$_isCamOn');
    } catch (e, st) {
      AppLogger.error('RTC', 'Failed to fetch token', e, st);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-Join')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam, size: 100, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Ready to join? Check mic and camera.', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(_isMicOn ? Icons.mic : Icons.mic_off),
                  onPressed: () => setState(() => _isMicOn = !_isMicOn),
                  color: _isMicOn ? Colors.green : Colors.red,
                  iconSize: 48,
                ),
                const SizedBox(width: 32),
                IconButton(
                  icon: Icon(_isCamOn ? Icons.videocam : Icons.videocam_off),
                  onPressed: () => setState(() => _isCamOn = !_isCamOn),
                  color: _isCamOn ? Colors.green : Colors.red,
                  iconSize: 48,
                ),
              ],
            ),
            const SizedBox(height: 48),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _joinCall,
                    child: const Text('Join Call'),
                  ),
          ],
        ),
      ),
    );
  }
}
