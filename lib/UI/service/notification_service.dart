import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final DateTime timestamp;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'general',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      isRead: json['isRead'] ?? false,
    );
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      type: type,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  IO.Socket? _socket;
  final List<NotificationModel> _notifications = [];
  bool _isInitialized = false;
  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();

  // Getters
  List<NotificationModel> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get isInitialized => _isInitialized;
  bool get isConnected => _socket?.connected ?? false;
  Stream<bool> get connectionStatus => _connectionController.stream;

  Future<void> initSocket(String userId, {String? serverUrl}) async {
    try {
      print('🚀 Initializing socket for user: $userId');
      print('🌐 Server URL: ${serverUrl ?? 'ws://localhost:3000'}');

      if (_socket != null) {
        print('🔄 Disposing existing socket');
        _socket!.dispose();
      }

      _socket = IO.io(serverUrl ?? 'ws://localhost:3000', <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
        'reconnection': true,
        'reconnectionAttempts': 5,
        'reconnectionDelay': 1000,
        'timeout': 20000,
      });

      _setupSocketListeners(userId);
      _isInitialized = true;

      print('✅ Socket initialized successfully');
    } catch (e) {
      print('❌ Socket initialization error: $e');
      _isInitialized = false;
    }
  }

  void _setupSocketListeners(String userId) {
    if (_socket == null) return;

    // Connection events
    _socket!.on('connect', (data) {
      print('✅ Socket connected successfully');
      _connectionController.add(true);
      joinUserRoom(userId);
    });

    _socket!.on('disconnect', (data) {
      print('❌ Socket disconnected');
      _connectionController.add(false);
    });

    _socket!.on('connect_error', (data) {
      print('🚨 Socket connection error: $data');
      _connectionController.add(false);
    });

    _socket!.on('error', (data) {
      print('🚨 Socket error: $data');
    });

    // Debug: Listen to all events
    _socket!.onAny((event, data) {
      print('🔍 Socket received event: $event');
      print('🔍 Event data: $data');
    });

    // Notification events - Listen to multiple possible event names
    _socket!.on('notification', _handleSocketNotification);
    _socket!.on('newNotification', _handleSocketNotification);
    _socket!.on('userNotification', _handleSocketNotification);

    // Profile specific notification
    _socket!.on('profileUpdated', _handleSocketNotification);
  }

  void _handleSocketNotification(dynamic data) {
    print('📨 Received notification data: $data');

    try {
      NotificationModel notification;

      if (data is Map<String, dynamic>) {
        notification = NotificationModel.fromJson(data);
      } else if (data is String) {
        // If data is string, create a simple notification
        notification = NotificationModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'New Notification',
          message: data,
          type: 'general',
          timestamp: DateTime.now(),
        );
      } else {
        print('❌ Invalid notification data format: $data');
        return;
      }

      addNotification(notification);
      print('✅ Notification added successfully: ${notification.title}');

    } catch (e) {
      print('❌ Error parsing notification: $e');
      print('❌ Raw data: $data');
    }
  }

  void joinUserRoom(String userId) {
    if (_socket?.connected == true) {
      print('🚪 Joining user room: $userId');
      _socket!.emit('join', userId);

      // Also try alternative join methods
      _socket!.emit('joinRoom', userId);
      _socket!.emit('joinUserRoom', userId);
    } else {
      print('❌ Cannot join room: Socket not connected');
    }
  }

  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    notifyListeners();
    print('📝 Notification added: ${notification.title}');
    print('📊 Total notifications: ${_notifications.length}');
    print('📊 Unread count: $unreadCount');
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
      print('✅ Marked notification as read: $notificationId');
    }
  }

  void markAllAsRead() {
    bool hasChanges = false;
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        hasChanges = true;
      }
    }
    if (hasChanges) {
      notifyListeners();
      print('✅ Marked all notifications as read');
    }
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
    print('🗑️ Cleared all notifications');
  }

  Future<void> reconnect() async {
    try {
      print('🔄 Attempting to reconnect...');
      if (_socket != null) {
        _socket!.connect();
        // Wait for connection
        await Future.delayed(const Duration(seconds: 2));
        print('🔄 Reconnect attempt completed. Connected: ${_socket!.connected}');
      }
    } catch (e) {
      print('❌ Reconnect error: $e');
    }
  }

  void dispose() {
    print('🧹 Disposing NotificationService');
    _connectionController.close();
    _socket?.dispose();
    _socket = null;
    _isInitialized = false;
    super.dispose();
  }

  // Test method to manually add notification for debugging
  void addTestNotification() {
    final testNotification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Test Notification',
      message: 'This is a test notification',
      type: 'test',
      timestamp: DateTime.now(),
    );
    addNotification(testNotification);
  }
}