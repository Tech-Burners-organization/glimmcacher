import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get_storage/get_storage.dart';
import 'package:glimmcatcher/UI/service/notification_service.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';
import 'package:glimmcatcher/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('Initializing storage...');
  await GetStorage.init();
  print('Storage initialized. Keys: ${GetStorage().getKeys()}');

  // Initialize Stripe with publishable key
  Stripe.publishableKey = StripeConfig.publishableKey;

  // Apply Stripe settings - this is crucial!
  await Stripe.instance.applySettings();

  print('Stripe initialized with key: ${StripeConfig.publishableKey.substring(0, 10)}...');

  // Initialize global services after a small delay
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _initializeGlobalServices();
  });

  runApp(Glimmcatcher());
}

class StripeConfig {
  // Test keys (use these during development)
  static const String testPublishableKey = 'pk_test_51Ri0bc2S8ijoWRpudBgNMP710mRX5L7tMrmZQNH3X43m1mY16iaS9Tpn4Km0ZjZkhph96RKZFPkIHlTjWTk73ZZv00wYGhbGx4';
  // Live keys (use these in production)
  static const String livePublishableKey = 'pk_test_51Ri0bc2S8ijoWRpudBgNMP710mRX5L7tMrmZQNH3X43m1mY16iaS9Tpn4Km0ZjZkhph96RKZFPkIHlTjWTk73ZZv00wYGhbGx4';

  // Debug flag to switch between test and live
  static const bool isDebugMode = true;
  static String get publishableKey => isDebugMode ? testPublishableKey : livePublishableKey;
}

Future<void> _initializeGlobalServices() async {
  try {
    final userId = UserService.getUserId();

    if (userId != null && userId.isNotEmpty) {
      print('🔔 User found, initializing global notification service for: $userId');

      // Get the singleton instance
      final notificationService = NotificationService();

      // Initialize notification service for this user
      await notificationService.initSocket(
        userId,
        serverUrl: 'https://glimmcatcher-backend.onrender.com',
      );

      print('✅ Global notification service initialized successfully');
    } else {
      print('⚠️ No user found during global initialization, notification service will be initialized when user logs in');
    }
  } catch (e) {
    print('❌ Error initializing global services: $e');
  }
}