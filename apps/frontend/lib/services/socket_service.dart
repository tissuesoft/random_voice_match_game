import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/env.dart';

typedef SocketCallback = void Function(dynamic data);

class SocketService {
  io.Socket? _socket;
  bool _connected = false;

  bool get isConnected => _connected && _socket?.connected == true;

  void connect(String token) {
    if (_socket != null) {
      _socket!.dispose();
      _socket = null;
    }

    _socket = io.io(
      Env.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': token})
          .enableReconnection()
          .setReconnectionAttempts(8)
          .setReconnectionDelay(1500)
          .build(),
    );

    _socket!
      ..onConnect((_) => _connected = true)
      ..onDisconnect((_) => _connected = false)
      ..onConnectError((err) => _connected = false)
      ..connect();
  }

  void on(String event, SocketCallback handler) {
    _socket?.on(event, handler);
  }

  void off(String event) {
    _socket?.off(event);
  }

  void emit(String event, [dynamic data]) {
    _socket?.emit(event, data);
  }

  Future<dynamic> emitWithAck(String event, dynamic data) async {
    final completer = _socket?.emitWithAck(event, data);
    return completer;
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _connected = false;
  }
}
