import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/socket_service.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider(this._socket);

  final SocketService _socket;

  final List<ChatMessage> _messages = [];
  String? _roomId;
  String? _error;
  bool _joined = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  String? get error => _error;
  bool get joined => _joined;

  void bindListeners() {
    _socket.on('chat:message', _onMessage);
    _socket.on('chat:history', _onHistory);
    _socket.on('chat:error', _onError);
  }

  void unbindListeners() {
    _socket.off('chat:message');
    _socket.off('chat:history');
    _socket.off('chat:error');
  }

  void _onMessage(dynamic data) {
    if (data is! Map) return;
    final msg = ChatMessage.fromJson(Map<String, dynamic>.from(data));
    if (_roomId != null && msg.matchRoomId != _roomId) return;
    if (_messages.any((m) => m.id == msg.id)) return;
    _messages.add(msg);
    notifyListeners();
  }

  void _onHistory(dynamic data) {
    if (data is! List) return;
    _messages
      ..clear()
      ..addAll(
        data.map(
          (e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      );
    notifyListeners();
  }

  void _onError(dynamic data) {
    if (data is Map) {
      _error = data['message']?.toString();
      notifyListeners();
    }
  }

  Future<void> join(String matchRoomId) async {
    _roomId = matchRoomId;
    _messages.clear();
    _error = null;
    _joined = false;
    notifyListeners();
    _socket.emit('chat:join', {'matchRoomId': matchRoomId});
    _joined = true;
    notifyListeners();
  }

  void send(String content) {
    final trimmed = content.trim();
    if (trimmed.isEmpty || _roomId == null) return;
    _socket.emit('chat:send', {
      'matchRoomId': _roomId,
      'content': trimmed,
    });
  }

  void leave() {
    if (_roomId != null) {
      _socket.emit('chat:leave', {'matchRoomId': _roomId});
    }
    _roomId = null;
    _messages.clear();
    _joined = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
