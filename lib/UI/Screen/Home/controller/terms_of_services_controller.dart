import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TermsOfServicesController extends GetxController {

  var isLoading = false.obs;
  var termsContent = ''.obs;
  var errorMessage = ''.obs;

  // API endpoint
  final String apiUrl = 'https://glimmcatcher-backend.onrender.com/api/v1/rules/terms-and-condition';

  @override
  void onInit() {
    super.onInit();
    fetchTermsAndConditions();
  }

  Future<void> fetchTermsAndConditions() async {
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
          termsContent.value = content;

          if (content.isEmpty) {
            termsContent.value = '';
          }
        } else {
          errorMessage.value = 'Failed to load terms and conditions';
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

  // Pull-to-refresh method
  Future<void> onRefresh() async {
    await fetchTermsAndConditions();
  }

  void retry() {
    fetchTermsAndConditions();
  }
}