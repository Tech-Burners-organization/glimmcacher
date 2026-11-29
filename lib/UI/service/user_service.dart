// Enhanced UserService with better debugging for profile images

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class UserService {
  static final _storage = GetStorage();

  // Keys (unchanged)
  static const String _userDataKey = 'user_data';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';
  static const String _userPhoneKey = 'user_phone';
  static const String _userGenderKey = 'user_gender';
  static const String _userCountryCodeKey = 'user_country_code';
  static const String _userRoleKey = 'user_role';
  static const String _userAccountTypeKey = 'user_account_type';
  static const String _userCreatedAtKey = 'user_created_at';
  static const String _userProfileImageKey = 'user_profile_image';

  // Save complete user data with enhanced image handling
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      print('Saving user data: $userData');

      // Save the entire object
      await _storage.write(_userDataKey, userData);

      // Save individual fields
      await _storage.write(_userIdKey, userData['_id']);
      await _storage.write(_userEmailKey, userData['email']);
      await _storage.write(_userNameKey, userData['fullName']);
      await _storage.write(_userPhoneKey, userData['phoneNumber']);
      await _storage.write(_userGenderKey, userData['gender']);
      await _storage.write(_userCountryCodeKey, userData['countryCode']);
      await _storage.write(_userRoleKey, userData['role']);
      await _storage.write(_userAccountTypeKey, userData['accountType']);
      await _storage.write(_userCreatedAtKey, userData['createdAt']);

      // Enhanced profile image handling
      String? imageUrl = _extractImageUrl(userData);
      if (imageUrl != null && imageUrl.isNotEmpty) {
        await _storage.write(_userProfileImageKey, imageUrl);
        print('✅ Profile image saved: $imageUrl');
      } else {
        print('⚠️ No profile image found in user data');
        print('Available keys: ${userData.keys.toList()}');
        if (userData['image'] != null) {
          print('Image data structure: ${userData['image']}');
        }
      }

      print('✅ User data saved successfully');
    } catch (e) {
      print('❌ Error saving user data: $e');
      rethrow;
    }
  }

  // Enhanced partial update with better image handling
  static Future<void> updateUserData(Map<String, dynamic> updatedData) async {
    try {
      final currentData = getUserData() ?? {};
      if (currentData.isEmpty) throw Exception('No existing user data found');

      print('🔄 Updating user data with: $updatedData');

      final newData = {
        ...currentData,
        ...updatedData,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      await _storage.write(_userDataKey, newData);

      // Update individual fields
      if (updatedData.containsKey('fullName')) {
        await _storage.write(_userNameKey, updatedData['fullName']);
      }
      if (updatedData.containsKey('gender')) {
        await _storage.write(_userGenderKey, updatedData['gender']);
      }
      if (updatedData.containsKey('phoneNumber')) {
        await _storage.write(_userPhoneKey, updatedData['phoneNumber']);
      }
      if (updatedData.containsKey('countryCode')) {
        await _storage.write(_userCountryCodeKey, updatedData['countryCode']);
      }

      // Enhanced profile image update
      if (updatedData.containsKey('profileImage')) {
        final imageUrl = updatedData['profileImage'];
        await _storage.write(_userProfileImageKey, imageUrl);
        print('✅ Updated profile image: $imageUrl');

        // Also update the main user data object
        newData['profileImage'] = imageUrl;
        await _storage.write(_userDataKey, newData);
      }

      print('✅ User data updated successfully');
      print('📊 Current profile image URL: ${getUserProfileImage()}');
    } catch (e, stackTrace) {
      print('❌ Error updating user data: $e');
      print('📍 Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Helper method to extract image URL from various possible locations
  static String? _extractImageUrl(Map<String, dynamic> userData) {
    // Try different possible locations for the image URL
    final possiblePaths = [
      'profileImage',
      'image.url',
      'image',
      'avatar',
      'photo'
    ];

    for (String path in possiblePaths) {
      final value = _getNestedValue(userData, path);
      if (value != null && value.toString().isNotEmpty) {
        print('Found image URL at path "$path": $value');
        return value.toString();
      }
    }

    return null;
  }

  // Helper to get nested values (e.g., 'image.url')
  static dynamic _getNestedValue(Map<String, dynamic> data, String path) {
    final keys = path.split('.');
    dynamic current = data;

    for (String key in keys) {
      if (current is Map<String, dynamic> && current.containsKey(key)) {
        current = current[key];
      } else {
        return null;
      }
    }

    return current;
  }

  // Getters (unchanged)
  static Map<String, dynamic>? getUserData() => _storage.read(_userDataKey);
  static String? getUserId() => _storage.read(_userIdKey);
  static String? getUserEmail() => _storage.read(_userEmailKey);
  static String? getUserName() => _storage.read(_userNameKey);
  static String? getUserPhone() => _storage.read(_userPhoneKey);
  static String? getUserGender() => _storage.read(_userGenderKey);
  static String? getUserCountryCode() => _storage.read(_userCountryCodeKey);
  static String? getUserRole() => _storage.read(_userRoleKey);
  static String? getUserAccountType() => _storage.read(_userAccountTypeKey);
  static String? getUserCreatedAt() => _storage.read(_userCreatedAtKey);

  // Enhanced profile image getter with debugging
  static String? getUserProfileImage() {
    final imageUrl = _storage.read(_userProfileImageKey);
    print('📷 Getting profile image: $imageUrl');
    return imageUrl;
  }

  static String getFormattedPhone() {
    final cc = getUserCountryCode() ?? '';
    final pn = getUserPhone() ?? '';
    return cc.isNotEmpty && pn.isNotEmpty ? '$cc $pn' : (pn.isNotEmpty ? pn : 'No phone number');
  }

  static bool hasUserData() => _storage.hasData(_userDataKey);

  static void clearUserData() {
    _storage.remove(_userDataKey);
    _storage.remove(_userIdKey);
    _storage.remove(_userEmailKey);
    _storage.remove(_userNameKey);
    _storage.remove(_userPhoneKey);
    _storage.remove(_userGenderKey);
    _storage.remove(_userCountryCodeKey);
    _storage.remove(_userRoleKey);
    _storage.remove(_userAccountTypeKey);
    _storage.remove(_userCreatedAtKey);
    _storage.remove(_userProfileImageKey);
    print('🗑️ User data cleared successfully');
  }

  static void logout() {
    clearUserData();
    print('👋 Complete logout - user data cleared');
  }

  static String getUserDisplayName() {
    final name = getUserName();
    final email = getUserEmail();
    return name?.isNotEmpty == true
        ? name!
        : (email?.isNotEmpty == true ? email!.split('@')[0] : 'User');
  }

  static String getUserInitials() {
    final name = getUserName();
    if (name != null && name.isNotEmpty) {
      final parts = name.trim().split(' ');
      return parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : parts[0][0].toUpperCase();
    }
    final email = getUserEmail();
    return email?.isNotEmpty == true ? email![0].toUpperCase() : 'U';
  }

  // Debug method to print all user data
  static void debugPrintUserData() {
    print('🔍 === USER DATA DEBUG ===');
    print('User Data: ${getUserData()}');
    print('Profile Image: ${getUserProfileImage()}');
    print('Name: ${getUserName()}');
    print('Email: ${getUserEmail()}');
    print('=========================');
  }

  static bool isUserVerified() {
    final userData = getUserData();
    return userData?['isVerified'] ?? false;
  }

  static bool isUserActive() {
    final userData = getUserData();
    return userData?['isActive'] ?? false;
  }

  static String getFormattedCreatedDate() {
    final createdAt = getUserCreatedAt();
    if (createdAt != null) {
      try {
        final date = DateTime.parse(createdAt);
        return '${date.day}/${date.month}/${date.year}';
      } catch (e) {
        print('Error parsing createdAt: $e');
      }
    }
    return 'Unknown';
  }
}