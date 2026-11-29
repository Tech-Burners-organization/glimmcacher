import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Home/main_bottom_navbar_screen.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class TextScreenController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final textController = TextEditingController();
  final titleController = TextEditingController();
  var isLoading = false.obs;

  String? get authToken => TokenService.getLoginToken();

  @override
  void onClose() {
    textController.dispose();
    titleController.dispose();
    super.onClose();
  }

  String? validateText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please type';
    }
    return null;
  }

  String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a title';
    }
    return null;
  }

  Future<void> saveText() async {
    if (!formKey.currentState!.validate()) return;

    if (authToken == null) {
      Get.snackbar(
        'Error',
        'Authentication token not found',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      final response = await _createNote(
        titleController.text.trim(),
        textController.text.trim(),
      );

      if (response['success'] == true) {
        Get.snackbar(
          'Success',
          response['message'] ?? 'Note added successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Clear the form
        titleController.clear();
        textController.clear();

        // Navigate to main screen
        Get.to(() => const MainButtonNavbarScreen());
      } else {
        throw Exception(response['message'] ?? 'Failed to save note');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save note: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, dynamic>> _createNote(String title, String description) async {
    const String apiUrl = 'https://glimmcatcher-backend.onrender.com/api/v1/wallet/create-notes';

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'title': title,
        'description': description,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }
}