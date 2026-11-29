import 'package:http/http.dart' as http;
import 'dart:convert';

class PaymentApiService {
  static const String baseUrl = 'https://glimmcatcher-backend.onrender.com/api/v1';

  // Subscription API
  static Future<Map<String, dynamic>?> createPaymentIntent({required int amount, required String authToken,}) async {
    try {
      String bearerToken = authToken.startsWith('Bearer ') ? authToken : 'Bearer $authToken';
      final response = await http.post(Uri.parse('$baseUrl/payment/create-payment-intent'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': bearerToken,
        },
        body: jsonEncode({
          "amount": amount
        }),
      );

      print('Subscriptions Status Code: ${response.statusCode}');
      print('Subscriptions Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to create payment intent: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }

}