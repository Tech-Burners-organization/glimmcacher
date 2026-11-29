import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Subscription/payment_field_screen.dart';
import 'package:glimmcatcher/UI/service/payment_api_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';


class SubscriptionController extends GetxController {
  var isMonthly = true.obs;
  var isYearly = false.obs;
  var isLoading = false.obs;

  var clientSecret = ''.obs;

  int get selectedAmount => isMonthly.value ? 20 : 200;

  // Toggle subscription type
  void selectMonthly() {
    isMonthly.value = true;
    isYearly.value = false;
  }

  void selectYearly() {
    isMonthly.value = false;
    isYearly.value = true;
  }

  // Create payment intent using PaymentApiService
  Future<Map<String, dynamic>?> createPaymentIntent() async {
    try {
      isLoading.value = true;

      String? token = await getAuthToken();

      if (token == null) {
        Get.snackbar(
          'Error',
          'Authentication token not found',
          snackPosition: SnackPosition.BOTTOM,
        );
        return null;
      }

      // Use PaymentApiService for API call
      final data = await PaymentApiService.createPaymentIntent(
        amount: selectedAmount,
        authToken: token,
      );

      // Store client secret for later use
      if (data != null && data['data'] != null &&
          data['data']['clientSecret'] != null) {
        clientSecret.value = data['data']['clientSecret'];
      }

      return data;
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // Handle subscription process
  Future<void> handleSubscription() async {
    print('🔥 Subscribe button clicked - Amount: $selectedAmount');

    final paymentData = await createPaymentIntent();

    print('📊 Payment data received: $paymentData');

    if (paymentData != null) {
      print('🔑 Client Secret stored: ${clientSecret.value}');
      print('✅ Navigating to payment screen');
      Get.to(() => PaymentFieldScreen());
    } else {
      print('❌ Payment data is null');
    }
  }

  // SubscriptionController এ add করুন
  Future<void> savePaymentDetails(String transactionId) async {
    try {
      String? token = await getAuthToken();
      if (token == null) return;

      // Save payment to backend
      final response = await http.post(
        Uri.parse('https://glimmcatcher-backend.onrender.com/api/v1/payment/save-payment'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'amount': selectedAmount,
          'transactionId': transactionId,
          'subscriptionType': isMonthly.value ? 'monthly' : 'yearly',
          'status': 'succeeded',
        }),
      );

      if (response.statusCode == 200) {
        print('Payment saved successfully');
      }
    } catch (e) {
      print('Error saving payment: $e');
    }
  }

  Future<String?> getAuthToken() async {
    return TokenService.getLoginToken();
  }

  // Method to get stored client secret
  String getClientSecret() {
    return clientSecret.value;
  }

  // Clear client secret when needed
  void clearClientSecret() {
    clientSecret.value = '';
  }
}