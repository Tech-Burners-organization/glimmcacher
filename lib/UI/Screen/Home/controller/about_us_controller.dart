import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class AboutUsController extends GetxController {

  var isLoading = false.obs;
  var aboutContent = ''.obs;
  var errorMessage = ''.obs;

  final String apiUrl = 'https://glimmcatcher-backend.onrender.com/api/v1/rules/about';

  @override
  void onInit() {
    super.onInit();
    fetchAboutUs();
  }

  Future<void> fetchAboutUs() async {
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
          aboutContent.value = content;

          if (content.isEmpty) {
            aboutContent.value = '';
          }
        } else {
          errorMessage.value = 'Failed to load About Us';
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
    await fetchAboutUs();
  }

  void retry() {
    fetchAboutUs();
  }
}