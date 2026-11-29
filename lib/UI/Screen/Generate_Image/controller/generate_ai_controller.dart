import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:glimmcatcher/UI/Screen/Generate_Image/creating_splash_screen.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/result_generate_ai_screen.dart';

class GenerateAiController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController promptController = TextEditingController();

  /// Reactive flag for showing/hiding the prompt on result screen
  var isPromptVisible = true.obs;

  /// Loading states
  var isLoading = false.obs;
  var isSaving = false.obs;
  var isSharing = false.obs;

  /// Generated image data
  var generatedImageUrl = ''.obs;
  var openaiImageUrl = ''.obs;
  var s3ImageUrl = ''.obs;
  var s3ImageId = ''.obs; // Added for save API

  /// Error handling
  var errorMessage = ''.obs;

  /// Validate user prompt
  String? validatePrompt(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please type';
    }
    return null;
  }

  /// Handle image generation and navigate to splash screen
  void generateImage() {
    if (formKey.currentState!.validate()) {
      Get.to(() => const CreatingSplashScreen());
      _callGenerateImageApi();
    }
  }

  /// Call the API to generate AI image
  Future<void> _callGenerateImageApi() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Check if user is logged in
      if (!TokenService.isLoggedIn()) {
        errorMessage.value = 'Please login to generate images';
        _showErrorDialog();
        return;
      }

      const String apiUrl = 'https://glimmcatcher-backend.onrender.com/api/v1/wallet/create-ai-images';

      // Get the bearer token
      String bearerToken = await _getBearerToken();

      if (bearerToken.isEmpty) {
        errorMessage.value = 'Authentication token not found. Please login again.';
        _showErrorDialog();
        return;
      }

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $bearerToken',
        },
        body: jsonEncode({
          'prompt': promptController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          // Store the generated image URLs and ID
          final data = responseData['data'];
          openaiImageUrl.value = data['openaiImageUrl'] ?? '';
          s3ImageUrl.value = data['s3ImageUrl'] ?? '';
          s3ImageId.value = data['s3ImageId'] ?? '';
          generatedImageUrl.value = s3ImageUrl.value;

          // Navigate to result screen
          Get.off(() => const ResultGenerateAiScreen());
        } else {
          errorMessage.value = responseData['message'] ?? 'Failed to generate image';
          _showErrorDialog();
        }
      } else if (response.statusCode == 401) {
        errorMessage.value = 'Session expired. Please login again.';
        _showErrorDialog();
      } else {
        errorMessage.value = 'Server error: ${response.statusCode}';
        _showErrorDialog();
      }
    } catch (e) {
      errorMessage.value = 'Network error: ${e.toString()}';
      _showErrorDialog();
    } finally {
      isLoading.value = false;
    }
  }

  /// Save AI image to user's collection
  Future<bool> saveAiImage() async {
    try {
      isSaving.value = true;
      errorMessage.value = '';

      if (!TokenService.isLoggedIn()) {
        errorMessage.value = 'Please login to save images';
        return false;
      }

      if (s3ImageUrl.value.isEmpty || s3ImageId.value.isEmpty || promptController.text.trim().isEmpty) {
        errorMessage.value = 'Missing required image data';
        return false;
      }

      const String apiUrl = 'https://glimmcatcher-backend.onrender.com/api/v1/wallet/save-ai-images';
      String bearerToken = await _getBearerToken();

      if (bearerToken.isEmpty) {
        errorMessage.value = 'Authentication token not found. Please login again.';
        return false;
      }

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $bearerToken',
        },
        body: jsonEncode({
          'prompt': promptController.text.trim(),
          's3ImageUrl': s3ImageUrl.value,
          's3ImageId': s3ImageId.value,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          return true;
        } else {
          errorMessage.value = responseData['message'] ?? 'Failed to save image';
          return false;
        }
      } else if (response.statusCode == 401) {
        errorMessage.value = 'Session expired. Please login again.';
        return false;
      } else {
        errorMessage.value = 'Server error: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Network error: ${e.toString()}';
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  /// Get bearer token from TokenService
  Future<String> _getBearerToken() async {
    String? token = TokenService.getLoginToken();
    return token ?? '';
  }

  /// Show error dialog
  void _showErrorDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Error'),
        content: Text(errorMessage.value),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.back();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show success dialog
  void _showSuccessDialog(String message, {VoidCallback? onOk}) {
    Get.dialog(
      AlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              if (onOk != null) {
                onOk();
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Toggle whether the prompt should be shown
  void togglePromptVisibility() {
    isPromptVisible.toggle();
  }

  /// Clear the prompt field
  void clearPrompt() {
    promptController.clear();
  }

  /// Reset all data
  void resetData() {
    generatedImageUrl.value = '';
    openaiImageUrl.value = '';
    s3ImageUrl.value = '';
    s3ImageId.value = '';
    errorMessage.value = '';
    isLoading.value = false;
    isSaving.value = false;
    isSharing.value = false;
  }

  /// Get the current image URL (prioritizes S3, falls back to OpenAI)
  String getCurrentImageUrl() {
    return generatedImageUrl.value.isNotEmpty
        ? generatedImageUrl.value
        : openaiImageUrl.value;
  }

  /// Check if an image is available
  bool hasImage() {
    return generatedImageUrl.value.isNotEmpty || openaiImageUrl.value.isNotEmpty;
  }

  /// Check if image can be saved (has required data)
  bool canSaveImage() {
    return s3ImageUrl.value.isNotEmpty &&
        s3ImageId.value.isNotEmpty &&
        promptController.text.trim().isNotEmpty;
  }

  @override
  void onClose() {
    promptController.dispose();
    super.onClose();
  }
}