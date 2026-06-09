// lib/services/websocket_service.dart

class WebSocketService {
  static bool _isInitialized = false;

  /// Temporary disabled WebSocket connection
  static Future<void> connect() async {
    if (_isInitialized) return;

    _isInitialized = true;

    // TODO: Enable WebSocket when backend is ready
    // final socket = IO.io(...);

    // ignore: avoid_print
    print('[WebSocketService] WebSocket is currently disabled');
  }

  static void disconnect() {
    // no-op for now
    _isInitialized = false;
  }
}