import '../models/match_status.dart';
import 'socket_service.dart';

class MatchingService {
  MatchingService(this._socket);

  final SocketService _socket;

  void onStatus(void Function(MatchStatusEvent event) handler) {
    _socket.on('match:status', (data) {
      if (data is Map) {
        handler(MatchStatusEvent.fromJson(Map<String, dynamic>.from(data)));
      }
    });
  }

  void offStatus() => _socket.off('match:status');

  void startMatch({required String gameId, required List<String> playStyles}) {
    _socket.emit('match:start', {
      'gameId': gameId,
      'playStyles': playStyles,
    });
  }

  void cancelMatch() => _socket.emit('match:cancel');

  void notifyJoined(String matchRoomId) {
    _socket.emit('match:joined', {'matchRoomId': matchRoomId});
  }
}
