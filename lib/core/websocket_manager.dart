// lib/core/websocket_manager.dart

import 'dart:async';
import 'package:logger/logger.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class WebSocketManager {
  // --- Singleton Setup ---
  static final WebSocketManager _instance = WebSocketManager._internal();
  factory WebSocketManager() => _instance;
  WebSocketManager._internal();

  // --- Class Members ---
  final _logger = Logger();
  late IO.Socket _socket;

  // We use a StreamController to broadcast order updates to any listener (like our BLoC)
  final _orderUpdateController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get orderUpdates => _orderUpdateController.stream;

  void initSocket() {
    // IMPORTANT: Make sure the URL and namespace match your backend
    // The namespace is '/orders' from your @WebSocketGateway decorator
    _socket = IO.io('http://72.60.90.233:8001/orders', 
      IO.OptionBuilder()
        .setTransports(['websocket']) // Use WebSocket transport
        .disableAutoConnect() // We will connect manually
        .build()
    );

    _socket.connect();

    // --- Standard Listeners ---
    _socket.onConnect((_) {
      _logger.i('WebSocket connected: ${_socket.id}');
    });

    _socket.onDisconnect((_) {
      _logger.w('WebSocket disconnected');
    });

    _socket.onConnectError((data) {
      _logger.e('WebSocket connect error: $data');
    });

    // --- Custom Event Listeners (from your backend) ---
    _socket.on('order.updated', (data) {
      _logger.d('Received order.updated event: $data');
      // Add the received order data to our stream
      if (data is Map<String, dynamic>) {
        _orderUpdateController.add(data);
      }
    });
  }

  // Method to join a specific order's room
  void joinOrderRoom(String orderId) {
    _logger.i('Joining room for order: $orderId');
    _socket.emit('joinOrder', {'orderId': orderId});
  }

  // Method to leave a room when we're done tracking
  void leaveOrderRoom(String orderId) {
    _logger.i('Leaving room for order: $orderId');
    // Note: socket.io doesn't have a built-in 'leave' event from the client by default
    // but we can add this on the backend if needed. For now, we just stop listening.
  }
  
  void dispose() {
    _socket.dispose();
    _orderUpdateController.close();
  }
}