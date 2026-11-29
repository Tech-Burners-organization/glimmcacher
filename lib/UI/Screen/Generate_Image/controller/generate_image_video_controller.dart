import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:glimmcatcher/UI/Screen/Home/main_bottom_navbar_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart' as http_parser;



class GenerateImageVideoController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  final Rx<File?> image = Rx<File?>(null);
  final RxBool isLoading = false.obs;

  // Get bearer token from TokenService
  String? get bearerToken => TokenService.getLoginToken();

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final pickedImage = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 70, // Slightly increased for better quality
      );
      if (pickedImage != null) {
        image.value = File(pickedImage.path);

        // Check file size after compression
        final fileSize = await image.value!.length();
        debugPrint('Compressed image size: ${fileSize} bytes (${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB)');

        // Check MIME type
        final mimeType = lookupMimeType(image.value!.path);
        debugPrint('Detected MIME type: $mimeType');

        if (fileSize > 50 * 1024 * 1024) { // 50MB limit as mentioned
          Get.snackbar(
            'File Too Large',
            'File size is ${(fileSize / 1024 / 1024).toStringAsFixed(1)}MB. Maximum allowed is 50MB.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
          image.value = null;
          return;
        }

        if (fileSize > 10 * 1024 * 1024) { // If > 10MB, warn user
          Get.snackbar(
            'Large File',
            'Image is ${(fileSize / 1024 / 1024).toStringAsFixed(1)}MB. Upload may take longer.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      if (Get.isDialogOpen ?? false) Get.back();
    }
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (image.value == null) {
      Get.snackbar(
        'Error',
        'Please select an image',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (bearerToken == null) {
      Get.snackbar(
        'Error',
        'Please login first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Add diagnostics before upload
    debugPrint('=== STARTING UPLOAD PROCESS ===');
    debugPrint('Title: "${titleController.text.trim()}"');
    debugPrint('Description: "${descriptionController.text.trim()}"');
    debugPrint('Token exists: ${bearerToken != null}');

    final imageSize = await image.value!.length();
    final mimeType = lookupMimeType(image.value!.path);
    debugPrint('Image size: $imageSize bytes');
    debugPrint('Image path: ${image.value!.path}');
    debugPrint('MIME type: $mimeType');

    isLoading.value = true;

    try {
      await _uploadWithImprovedHandling();

      Get.snackbar(
        'Success',
        'Image uploaded successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.to(() => const MainButtonNavbarScreen());

    } catch (e) {
      debugPrint('Upload failed: $e');
      Get.snackbar(
        'Upload Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _uploadWithImprovedHandling() async {
    const String apiUrl = 'https://glimmcatcher-backend.onrender.com/api/v1/wallet/insert-videos-or-images';

    int maxRetries = 3;
    int attempt = 0;

    while (attempt < maxRetries) {
      attempt++;
      debugPrint('Upload attempt $attempt of $maxRetries');

      http.Client? client;

      try {
        // Create a new client for each attempt
        client = http.Client();

        // Check file size before upload
        final fileSize = await image.value!.length();
        debugPrint('Uploading file size: $fileSize bytes');

        // Get MIME type
        final mimeType = lookupMimeType(image.value!.path);
        debugPrint('File MIME type: $mimeType');

        // Create multipart request
        var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

        // Set headers - keep it simple like Postman
        request.headers.addAll({
          'Authorization': 'Bearer $bearerToken',
        });

        // Add form fields
        request.fields['title'] = titleController.text.trim();
        request.fields['description'] = descriptionController.text.trim();

        // Debug: Log what we're sending
        debugPrint('Request fields: ${request.fields}');

        // Add image file with proper MIME type
        var multipartFile = await http.MultipartFile.fromPath(
          'images', // Field name must match server expectation
          image.value!.path,
          filename: _generateProperFilename(),
          contentType: _parseMediaType(mimeType), // Explicitly set content type
        );

        request.files.add(multipartFile);
        debugPrint('Added file: ${multipartFile.filename} (${multipartFile.length} bytes) - ContentType: ${multipartFile.contentType}');

        debugPrint('Sending request...');

        // Send request with appropriate timeout based on file size
        Duration timeout = _calculateTimeout(fileSize);
        debugPrint('Using timeout: ${timeout.inSeconds} seconds');

        var streamedResponse = await client.send(request).timeout(
          timeout,
          onTimeout: () {
            throw TimeoutException('Upload timeout after ${timeout.inSeconds} seconds');
          },
        );

        debugPrint('Got response stream, status: ${streamedResponse.statusCode}');

        // Convert to regular response with timeout
        var response = await http.Response.fromStream(streamedResponse).timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException('Response reading timeout');
          },
        );

        debugPrint('Response received - Status: ${response.statusCode}');
        debugPrint('Response length: ${response.body.length}');

        // Log the response body for debugging server errors
        if (response.statusCode >= 400) {
          debugPrint('Error response body: ${response.body}');
        }

        if (response.statusCode == 200 || response.statusCode == 201) {
          // Success
          try {
            var responseData = json.decode(response.body);
            if (responseData['success'] == true) {
              debugPrint('Upload successful!');
              _clearForm();
              return; // Exit retry loop on success
            } else {
              throw Exception(responseData['message'] ?? 'Upload failed');
            }
          } catch (jsonError) {
            debugPrint('JSON parsing error: $jsonError');
            throw Exception('Server response format error');
          }
        } else if (response.statusCode == 413) {
          throw Exception('File too large (${(fileSize / 1024 / 1024).toStringAsFixed(1)}MB). Please choose a smaller image.');
        } else if (response.statusCode == 401) {
          throw Exception('Session expired. Please login again.');
        } else if (response.statusCode == 400) {
          // Bad request - often indicates file type issue
          var errorMsg = 'Invalid file format or request';
          try {
            var errorData = json.decode(response.body);
            errorMsg = errorData['message'] ?? errorMsg;
          } catch (e) {
            // Keep default message
          }
          throw Exception(errorMsg);
        } else if (response.statusCode >= 500) {
          // Server error - retry might help
          if (attempt < maxRetries) {
            debugPrint('Server error ${response.statusCode}, retrying...');
            await Future.delayed(Duration(seconds: attempt * 2));
            continue;
          } else {
            throw Exception('Server error (${response.statusCode}). Please try again later.');
          }
        } else {
          throw Exception('Upload failed with status ${response.statusCode}');
        }

      } on TimeoutException catch (e) {
        debugPrint('Timeout on attempt $attempt: $e');
        if (attempt < maxRetries) {
          debugPrint('Retrying due to timeout...');
          await Future.delayed(Duration(seconds: attempt * 2));
          continue;
        } else {
          throw Exception('Upload timeout. Please check your internet connection and try again.');
        }

      } on SocketException catch (e) {
        debugPrint('Network error on attempt $attempt: $e');
        if (attempt < maxRetries) {
          debugPrint('Retrying due to network error...');
          await Future.delayed(Duration(seconds: attempt * 2));
          continue;
        } else {
          throw Exception('Network error. Please check your internet connection.');
        }

      } on http.ClientException catch (e) {
        debugPrint('Client error on attempt $attempt: $e');

        // Handle specific client exceptions
        if (e.message.contains('Connection closed') ||
            e.message.contains('Connection reset') ||
            e.message.contains('Broken pipe')) {

          if (attempt < maxRetries) {
            debugPrint('Connection issue, retrying...');
            await Future.delayed(Duration(seconds: attempt * 3)); // Longer delay for connection issues
            continue;
          } else {
            throw Exception('Connection failed. Please try again with a better internet connection.');
          }
        } else {
          throw Exception('Network error: ${e.message}');
        }

      } catch (e) {
        debugPrint('Unexpected error on attempt $attempt: $e');
        if (attempt < maxRetries && e.toString().contains('Connection')) {
          debugPrint('Retrying due to connection issue...');
          await Future.delayed(Duration(seconds: attempt * 2));
          continue;
        } else {
          rethrow;
        }
      } finally {
        // Always close the client
        client?.close();
      }
    }

    throw Exception('Failed to upload after $maxRetries attempts');
  }

  // Helper method to generate proper filename with extension
  String _generateProperFilename() {
    final originalPath = image.value!.path;
    final extension = originalPath.split('.').last.toLowerCase();

    // Ensure we have a proper image extension
    final validExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];

    if (validExtensions.contains(extension)) {
      return 'image_${DateTime.now().millisecondsSinceEpoch}.$extension';
    } else {
      // Default to jpg if no valid extension found
      return 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
    }
  }

  // Helper method to parse media type from MIME type string
  http_parser.MediaType? _parseMediaType(String? mimeType) {
    if (mimeType == null) return null;

    try {
      final parts = mimeType.split('/');
      if (parts.length == 2) {
        return http_parser.MediaType(parts[0], parts[1]);
      }
    } catch (e) {
      debugPrint('Error parsing media type: $e');
    }

    return null;
  }

  Duration _calculateTimeout(int fileSize) {
    // Base timeout of 60 seconds
    int baseSeconds = 60;

    // Add extra time based on file size (1 second per 100KB)
    int extraSeconds = (fileSize / (100 * 1024)).ceil();

    // For very large files (>10MB), add more time
    if (fileSize > 10 * 1024 * 1024) {
      extraSeconds += 60; // Extra minute for large files
    }

    // Cap at 5 minutes maximum for very large files
    int totalSeconds = (baseSeconds + extraSeconds).clamp(60, 300);

    return Duration(seconds: totalSeconds);
  }

  void _clearForm() {
    titleController.clear();
    descriptionController.clear();
    image.value = null;
  }

  // Optional: Method to check network connectivity
  Future<bool> checkConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}