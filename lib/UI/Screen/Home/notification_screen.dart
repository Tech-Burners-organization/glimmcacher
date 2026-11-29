import 'dart:async';

import 'package:flutter/material.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/service/notification_service.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationService _notificationService = NotificationService();
  bool _isListening = false;
  StreamSubscription<bool>? _connectionSubscription;

  @override
  void initState() {
    super.initState();
    _setupNotificationListener();
    _checkUserAndConnect();

    _connectionSubscription = _notificationService.connectionStatus.listen((_) {
      if (mounted) setState(() {});
    });
  }

  void _setupNotificationListener() {
    if (!_isListening) {
      _notificationService.addListener(_onNotificationUpdate);
      _isListening = true;
    }
  }

  void _checkUserAndConnect() async {
    final userId = UserService.getUserId();
    print('🔍 Retrieved userId: $userId'); // Debug log

    if (userId != null && userId.isNotEmpty) {
      if (!_notificationService.isInitialized || !_notificationService.isConnected) {
        print('🚀 Initializing socket for user: $userId'); // Debug log
        await _notificationService.initSocket(
          userId,
          serverUrl: 'https://glimmcatcher-backend.onrender.com',
        );
      }
      _notificationService.joinUserRoom(userId);
    } else {
      print('❌ No userId found or empty userId'); // Debug log
    }
  }

  void _onNotificationUpdate() {
    if (mounted) setState(() {});
  }

  void _markAsRead(NotificationModel notification) {
    if (!notification.isRead) {
      _notificationService.markAsRead(notification.id);
    }
  }

  void _showNotificationDetails(NotificationModel notification) {
    _markAsRead(notification);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _getNotificationIcon(notification.type),
              color: _getNotificationColor(notification.type),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                notification.title,
                style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.message),
            const SizedBox(height: 16),
            Text(
              'Received: ${_formatTimestamp(notification.timestamp)}',
              style: GoogleFonts.urbanist(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'payment': return Icons.payment;
      case 'success': return Icons.check_circle;
      case 'warning': return Icons.warning;
      case 'error': return Icons.error;
      default: return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type.toLowerCase()) {
      case 'payment': return Colors.green;
      case 'success': return Colors.green;
      case 'warning': return Colors.orange;
      case 'error': return Colors.red;
      default: return Color(0xffDB92FE);
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Notifications',
            style: GoogleFonts.urbanist(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'ll see notifications here when you receive them',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // Debug info for development
          if (!_notificationService.isConnected)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: Colors.red[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[300]!),
              ),
              child: Column(
                children: [
                  Icon(Icons.wifi_off, color: Colors.red[700]),
                  const SizedBox(height: 8),
                  Text(
                    'Socket Disconnected',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Pull to refresh to reconnect',
                    style: TextStyle(color: Colors.red[600]),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: notification.isRead ? 0 : 2,
      color: notification.isRead ? Colors.grey[50] : Colors.white,
      child: InkWell(
        onTap: () => _showNotificationDetails(notification),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: notification.isRead
                    ? Colors.transparent
                    : _getNotificationColor(notification.type),
                radius: 4,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: _getNotificationColor(notification.type),
                          radius: 20,
                          child: Icon(
                            _getNotificationIcon(notification.type),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notification.title,
                                style: GoogleFonts.urbanist(
                                  fontWeight: notification.isRead
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                ),
                              ),
                              if (notification.message.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  notification.message,
                                  style: GoogleFonts.urbanist(
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                _formatTimestamp(notification.timestamp),
                                style: GoogleFonts.urbanist(
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Enhanced refresh handler with better error handling
  Future<void> _handleRefresh() async {
    try {
      final userId = UserService.getUserId();
      print('🔄 Refreshing connection for user: $userId'); // Debug log

      if (userId != null && userId.isNotEmpty) {
        // Force reconnect
        await _notificationService.reconnect();

        // Wait a bit for connection to establish
        await Future.delayed(const Duration(seconds: 1));

        // Join user room again
        _notificationService.joinUserRoom(userId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_notificationService.isConnected
                  ? 'Connected successfully!'
                  : 'Connection failed. Please try again.'),
              backgroundColor: _notificationService.isConnected
                  ? Colors.green
                  : Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No user ID found. Please login again.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Refresh error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to refresh connection'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          // Connection status indicator
          // Container(
          //   margin: const EdgeInsets.only(right: 8),
          //   child: Icon(
          //     _notificationService.isConnected
          //         ? Icons.wifi
          //         : Icons.wifi_off,
          //     color: _notificationService.isConnected
          //         ? Colors.green
          //         : Colors.red,
          //     size: 20,
          //   ),
          // ),

          if (_notificationService.notifications.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'mark_all_read') {
                  _notificationService.markAllAsRead();
                } else if (value == 'clear_all') {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Clear All Notifications'),
                      content: const Text('Are you sure you want to clear all notifications?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            _notificationService.clearAll();
                            Navigator.pop(context);
                          },
                          child: const Text('Clear All'),
                        ),
                      ],
                    ),
                  );
                } else if (value == 'reconnect') {
                  _handleRefresh();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'mark_all_read',
                  child: Row(
                    children: [
                      Icon(Icons.done_all),
                      SizedBox(width: 8),
                      Text('Mark All as Read'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Row(
                    children: [
                      Icon(Icons.clear_all),
                      SizedBox(width: 8),
                      Text('Clear All'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'reconnect',
                  child: Row(
                    children: [
                      Icon(Icons.refresh),
                      SizedBox(width: 8),
                      Text('Reconnect'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          // Connection status banner
          // if (!_notificationService.isConnected)
          //   Container(
          //     width: double.infinity,
          //     padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          //     color: Colors.red[600],
          //     child: Row(
          //       children: [
          //         const Icon(Icons.wifi_off, color: Colors.white, size: 16),
          //         const SizedBox(width: 8),
          //         const Expanded(
          //           child: Text(
          //             'Disconnected. Pull to refresh to reconnect.',
          //             style: TextStyle(color: Colors.white, fontSize: 12),
          //           ),
          //         ),
          //         TextButton(
          //           onPressed: _handleRefresh,
          //           child: const Text(
          //             'Retry',
          //             style: TextStyle(color: Colors.white),
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),

          // Unread count badge
          if (_notificationService.unreadCount > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: Colors.blue[50],
              child: Text(
                '${_notificationService.unreadCount} unread notification${_notificationService.unreadCount == 1 ? '' : 's'}',
                style: GoogleFonts.urbanist(
                  color: Color(0xffDB92FE),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          Expanded(
            child: _notificationService.notifications.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _handleRefresh,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: _notificationService.notifications.length,
                itemBuilder: (context, index) {
                  final notification = _notificationService.notifications[index];
                  return _buildNotificationItem(notification);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _connectionSubscription?.cancel();
    if (_isListening) {
      _notificationService.removeListener(_onNotificationUpdate);
    }
    super.dispose();
  }
}