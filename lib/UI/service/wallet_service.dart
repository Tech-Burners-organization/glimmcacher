import 'dart:convert';
import 'package:glimmcatcher/UI/Screen/Wallet/models/wallet_data.dart';
import 'package:http/http.dart' as http;

class WalletService {
  static const String baseUrl = 'https://glimmcatcher-backend.onrender.com/api/v1';

  static Future<WalletResponse> getWalletData({
    required String token,
    int page = 1,
    int limit = 10,
    String? type,
  }) async {
    try {
      String url = '$baseUrl/wallet?page=$page&limit=$limit';
      if (type != null && type.isNotEmpty) {
        url += '&type=$type';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return WalletResponse.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load wallet data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Enhanced delete method with extensive debugging
  static Future<bool> deleteWalletItem({
    required String token,
    required String itemId,
  }) async {
    try {
      // Debug: Print the exact URL being called
      final url = '$baseUrl/wallet/$itemId';
      print('🔥 DELETE REQUEST DEBUG:');
      print('📍 URL: $url');
      print('🔑 Item ID: $itemId');
      print('🎫 Token: ${token.substring(0, 20)}...');

      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      // Debug: Print full response details
      print('📊 RESPONSE DEBUG:');
      print('📈 Status Code: ${response.statusCode}');
      print('📝 Response Body: ${response.body}');
      print('📋 Response Headers: ${response.headers}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Delete API returned success status');

        // Parse response body to check for actual deletion confirmation
        if (response.body.isNotEmpty) {
          try {
            final responseData = json.decode(response.body);
            print('📄 Parsed Response: $responseData');

            // Check if response contains success confirmation
            if (responseData.containsKey('success')) {
              print('🎯 Success field: ${responseData['success']}');
              return responseData['success'] == true;
            }

            if (responseData.containsKey('message')) {
              print('💬 Message: ${responseData['message']}');
            }
          } catch (e) {
            print('⚠️ Failed to parse response body: $e');
          }
        }

        return true;
      } else if (response.statusCode == 404) {
        print('❌ Item not found (404)');
        throw Exception('Item not found');
      } else if (response.statusCode == 401) {
        print('🚫 Unauthorized access (401)');
        throw Exception('Unauthorized access');
      } else {
        print('❌ Delete failed with status: ${response.statusCode}');
        try {
          final responseBody = json.decode(response.body);
          print('📄 Error Response: $responseBody');
          throw Exception(responseBody['message'] ?? 'Failed to delete item');
        } catch (e) {
          throw Exception('Failed to delete item: ${response.statusCode}');
        }
      }
    } catch (e) {
      print('💥 DELETE ERROR: $e');
      throw Exception('Network error: $e');
    }
  }

  // Alternative delete method with different endpoint structure
  static Future<bool> deleteWalletItemAlternative({
    required String token,
    required String itemId,
  }) async {
    try {
      // Try different possible endpoint structures
      final List<String> possibleEndpoints = [
        '$baseUrl/wallet/delete/$itemId',
        '$baseUrl/wallet/remove/$itemId',
        '$baseUrl/wallets/$itemId',
        '$baseUrl/wallet/$itemId/delete',
      ];

      for (String endpoint in possibleEndpoints) {
        print('🔍 Trying endpoint: $endpoint');

        final response = await http.delete(
          Uri.parse(endpoint),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        print('📊 Response for $endpoint: ${response.statusCode}');

        if (response.statusCode == 200 || response.statusCode == 204) {
          print('✅ Success with endpoint: $endpoint');
          return true;
        }
      }

      return false;
    } catch (e) {
      print('💥 Alternative delete error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Method to verify if item is actually deleted
  static Future<bool> verifyItemDeleted({
    required String token,
    required String itemId,
  }) async {
    try {
      print('🔍 Verifying if item $itemId is deleted...');

      // Fetch wallet data to check if item still exists
      final walletData = await getWalletData(token: token, limit: 100);

      // Check if the item still exists in the response
      final itemExists = walletData.data?.any((item) => item.id == itemId) ?? false;

      print('📊 Item exists after delete: $itemExists');

      return !itemExists; // Return true if item is NOT found (successfully deleted)
    } catch (e) {
      print('❌ Error verifying deletion: $e');
      return false;
    }
  }

  // Enhanced delete with verification
  static Future<bool> deleteWalletItemWithVerification({
    required String token,
    required String itemId,
  }) async {
    try {
      // Step 1: Attempt to delete
      print('🎯 Step 1: Attempting to delete item $itemId');
      bool deleteResult = await deleteWalletItem(token: token, itemId: itemId);

      if (!deleteResult) {
        print('❌ Delete API returned false');
        return false;
      }

      // Step 2: Wait a moment for server processing
      print('⏳ Step 2: Waiting for server processing...');
      await Future.delayed(Duration(seconds: 1));

      // Step 3: Verify deletion
      print('🔍 Step 3: Verifying deletion...');
      bool isDeleted = await verifyItemDeleted(token: token, itemId: itemId);

      if (isDeleted) {
        print('✅ Item successfully deleted and verified');
      } else {
        print('❌ Item still exists after delete operation');
      }

      return isDeleted;
    } catch (e) {
      print('💥 Delete with verification error: $e');
      throw Exception('Delete verification failed: $e');
    }
  }

  // Method to check API endpoint structure
  static Future<void> debugApiStructure({
    required String token,
  }) async {
    try {
      print('🔍 DEBUGGING API STRUCTURE:');

      // Test different base endpoints
      final List<String> testEndpoints = [
        '$baseUrl/wallet',
        '$baseUrl/wallets',
        '$baseUrl/wallet/list',
      ];

      for (String endpoint in testEndpoints) {
        try {
          final response = await http.get(
            Uri.parse(endpoint),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          );

          print('📊 $endpoint: ${response.statusCode}');
          if (response.statusCode == 200) {
            print('✅ Valid endpoint: $endpoint');
          }
        } catch (e) {
          print('❌ $endpoint: Error - $e');
        }
      }
    } catch (e) {
      print('💥 Debug API structure error: $e');
    }
  }

  // Batch delete multiple items
  static Future<Map<String, bool>> deleteMultipleWalletItems({
    required String token,
    required List<String> itemIds,
  }) async {
    Map<String, bool> results = {};

    for (String itemId in itemIds) {
      try {
        bool success = await deleteWalletItemWithVerification(token: token, itemId: itemId);
        results[itemId] = success;
      } catch (e) {
        print('❌ Failed to delete item $itemId: $e');
        results[itemId] = false;
      }
    }

    return results;
  }
}