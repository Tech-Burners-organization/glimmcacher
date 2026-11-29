import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:email_validator/email_validator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:glimmcatcher/UI/Screen/Home/main_bottom_navbar_screen.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';

class ProfileUpdateController extends GetxController {
  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Text controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  // Observable variables
  var selectedGender = Rxn<String>();
  var phoneNumber = Rxn<String>();
  var countryCode = Rxn<String>();
  var image = Rxn<File>();
  var networkImageUrl = Rxn<String>();
  var isLoading = false.obs;

  // Dial code mapping
  final Map<String, String> dialCodeToCountryCode = {
    '+880': 'BD', '+1': 'US', '+44': 'GB', '+91': 'IN',
    '+86': 'CN', '+81': 'JP', '+49': 'DE', '+33': 'FR',
    '+39': 'IT', '+7': 'RU', '+52': 'MX', '+55': 'BR',
    '+54': 'AR', '+34': 'ES', '+31': 'NL', '+46': 'SE',
    '+47': 'NO', '+45': 'DK', '+41': 'CH', '+43': 'AT',
    '+32': 'BE', '+353': 'IE', '+351': 'PT', '+30': 'GR',
    '+90': 'TR', '+971': 'AE', '+966': 'SA', '+20': 'EG',
    '+27': 'ZA', '+234': 'NG', '+254': 'KE', '+60': 'MY',
    '+65': 'SG', '+66': 'TH', '+84': 'VN', '+63': 'PH',
    '+62': 'ID', '+82': 'KR', '+61': 'AU', '+64': 'NZ',
  };

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void loadUserData() {
    final userData = UserService.getUserData();
    if (userData != null) {
      nameController.text = UserService.getUserName() ?? '';
      emailController.text = UserService.getUserEmail() ?? '';
      phoneController.text = UserService.getUserPhone() ?? '';
      phoneNumber.value = UserService.getUserPhone();
      countryCode.value = UserService.getUserCountryCode();
      selectedGender.value = UserService.getUserGender();
      networkImageUrl.value = UserService.getUserProfileImage();

      print('Loaded profile image URL: ${networkImageUrl.value}');
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final pickedImage = await ImagePicker().pickImage(source: source);
      if (pickedImage != null) {
        image.value = File(pickedImage.path);
        print('Image picked: ${pickedImage.path}');
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    } finally {
      Get.back(); // Close dialog
    }
  }

  String getInitialCountryCode() {
    final userCountryCode = UserService.getUserCountryCode();
    if (userCountryCode != null && userCountryCode.startsWith('+')) {
      return dialCodeToCountryCode[userCountryCode] ?? 'BD';
    }
    return userCountryCode ?? 'BD';
  }

  void onPhoneChanged(String number, String code) {
    phoneNumber.value = number;
    countryCode.value = '+$code';
  }

  void onGenderChanged(String? gender) {
    selectedGender.value = gender;
  }

  Future<void> showImagePickerDialog() {
    return Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.camera_alt, size: 40),
              onPressed: () => pickImage(ImageSource.camera),
            ),
            IconButton(
              icon: const Icon(Icons.photo_library, size: 40),
              onPressed: () => pickImage(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> updateProfile() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedGender.value == null || selectedGender.value!.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select gender',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      final result = await ApiService.updateProfile(
        fullName: nameController.text.trim(),
        gender: selectedGender.value!,
        profileImage: image.value,
      );

      print('Full API Result: $result');

      if (result['success'] == true) {
        final data = result['data'];
        if (data == null || data['updatedUser'] == null) {
          throw Exception("Missing updatedUser in API response");
        }

        final updatedUser = data['updatedUser'];

        // Extract image URL from updatedUser
        String? imageUrl;
        final imageData = updatedUser['image'];
        if (imageData != null) {
          if (imageData is Map && imageData['url'] != null) {
            imageUrl = imageData['url'] as String;
          } else if (imageData is String) {
            imageUrl = imageData;
          }
        }

        print('Extracted image URL: $imageUrl');

        final updatedData = {
          'fullName': nameController.text.trim(),
          'email': emailController.text.trim(),
          'phoneNumber': phoneNumber.value ?? UserService.getUserPhone(),
          'countryCode': countryCode.value ?? UserService.getUserCountryCode(),
          'gender': selectedGender.value,
        };

        if (imageUrl != null && imageUrl.isNotEmpty) {
          updatedData['profileImage'] = imageUrl;
          print('Adding profile image to update data: $imageUrl');
        }

        // Save to local storage
        try {
          await UserService.updateUserData(updatedData);
          print('UserService updated successfully');
        } catch (e) {
          print('Error updating UserService: $e');
        }

        loadUserData();
        image.value = null;

        Get.snackbar(
          'Success',
          result['message'] ?? 'Profile updated successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        await Future.delayed(const Duration(milliseconds: 500));
        Get.offAll(() => const MainButtonNavbarScreen());
      } else {
        Get.snackbar(
          'Error',
          result['message'] ?? 'Update failed',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e, stackTrace) {
      print('Error in updateProfile: $e');
      print('Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
  // Name validation
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your name';
    }
    return null;
  }

// Email validation
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your email';
    }
    if (!EmailValidator.validate(value.trim())) {
      return 'Enter a valid email';
    }
    return null;
  }

// Gender validation
  String? validateGender(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select gender';
    }
    return null;
  }

}