import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PrivacyPolicyController extends GetxController {

  var isLoading = false.obs;
  var privacyContent = ''.obs;
  var errorMessage = ''.obs;

  final String apiUrl = 'https://glimmcatcher-backend.onrender.com/api/v1/rules/privacy-policy';

  @override
  void onInit() {
    super.onInit();
    fetchPrivacyPolicy();
  }

  Future<void> fetchPrivacyPolicy() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true) {
          final content = jsonData['data']['content'] ?? '';
          privacyContent.value = content;

          if (content.isEmpty) {
            privacyContent.value = '';
          }
        } else {
          errorMessage.value = 'Failed to load Privacy Policy';
        }
      } else {
        errorMessage.value = 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      errorMessage.value = 'Network error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onRefresh() async {
    await fetchPrivacyPolicy();
  }

  void retry() {
    fetchPrivacyPolicy();
  }
}