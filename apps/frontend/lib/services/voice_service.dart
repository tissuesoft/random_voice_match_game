import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';
import '../config/env.dart';

class VoiceService extends ChangeNotifier {
  Room? _room;
  bool _muted = false;
  bool _speakerOn = true;
  bool _connecting = false;
  bool _connected = false;
  String? _error;
  final List<RemoteParticipant> _remoteParticipants = [];

  bool get isMuted => _muted;
  bool get isSpeakerOn => _speakerOn;
  bool get isConnecting => _connecting;
  bool get isConnected => _connected;
  bool get isStubMode => _error != null || (!_connected && !_connecting);
  String? get error => _error;
  List<RemoteParticipant> get remoteParticipants =>
      List.unmodifiable(_remoteParticipants);

  Future<void> connect({
    required String url,
    required String token,
    String? fallbackUrl,
  }) async {
    await disconnect();
    _connecting = true;
    _error = null;
    notifyListeners();

    try {
      final wsUrl = url.isNotEmpty ? url : (fallbackUrl ?? Env.livekitWsUrl);
      _room = Room(
        roomOptions: const RoomOptions(
          adaptiveStream: true,
          dynacast: true,
          defaultAudioPublishOptions: AudioPublishOptions(
            dtx: true,
          ),
        ),
      );

      _room!.addListener(_onRoomUpdate);

      await _room!.connect(wsUrl, token);
      await _room!.localParticipant?.setMicrophoneEnabled(!_muted);

      _connected = true;
      _syncParticipants();
    } catch (e) {
      _error = '음성 연결 실패 — 채팅은 계속 이용 가능합니다';
      _connected = false;
      if (kDebugMode) {
        debugPrint('LiveKit connect error: $e');
      }
    } finally {
      _connecting = false;
      notifyListeners();
    }
  }

  void _onRoomUpdate() => _syncParticipants();

  void _syncParticipants() {
    _remoteParticipants
      ..clear()
      ..addAll(_room?.remoteParticipants.values.toList() ?? []);
    notifyListeners();
  }

  Future<void> toggleMute() async {
    _muted = !_muted;
    if (_room != null && _connected) {
      await _room!.localParticipant?.setMicrophoneEnabled(!_muted);
    }
    notifyListeners();
  }

  Future<void> toggleSpeaker() async {
    _speakerOn = !_speakerOn;
    if (_room != null && _connected) {
      await Hardware.instance.setSpeakerphoneOn(_speakerOn);
    }
    notifyListeners();
  }

  Future<void> disconnect() async {
    _room?.removeListener(_onRoomUpdate);
    await _room?.disconnect();
    await _room?.dispose();
    _room = null;
    _connected = false;
    _connecting = false;
    _remoteParticipants.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
