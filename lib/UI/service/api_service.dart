import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

import 'package:http_parser/http_parser.dart';

class ApiService {
  static const String baseUrl = 'https://glimmcatcher-backend.onrender.com/api/v1';

  // Helper method to create headers with proper Bearer token format
  static Map<String, String> _createAuthHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Helper method to create headers for multipart requests
  static Map<String, String> _createMultipartAuthHeaders(String token) {
    return {
      'Authorization': 'Bearer $token',
    };
  }

  // Helper method to check if token is expired
  static bool _isTokenExpired(String token) {
    try {
      // Decode JWT payload (basic check)
      final parts = token.split('.');
      if (parts.length != 3) return true;

      final payload = parts[1];
      // Add padding if needed
      final normalizedPayload = payload.padRight(
          (payload.length + 3) ~/ 4 * 4,
          '='
      );

      final decoded = utf8.decode(base64.decode(normalizedPayload));
      final payloadMap = json.decode(decoded);

      final exp = payloadMap['exp'];
      if (exp == null) return false;

      final expirationTime = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();

      print('Token expires at: $expirationTime');
      print('Current time: $now');
      print('Token expired: ${now.isAfter(expirationTime)}');

      return now.isAfter(expirationTime);
    } catch (e) {
      print('Error checking token expiration: $e');
      return true; // Assume expired if we can't decode
    }
  }

  // Refresh access token using refresh token
  static Future<Map<String, dynamic>> refreshAccessToken() async {
    try {
      final refreshToken = TokenService.getRefreshToken();
      if (refreshToken == null) {
        return {
          'success': false,
          'message': 'No refresh token available',
          'requiresLogin': true,
        };
      }

      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $refreshToken',
        },
      );

      print('Refresh Token Status Code: ${response.statusCode}');
      print('Refresh Token Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        final newAccessToken = responseData['data']?['accessToken'];
        final newRefreshToken = responseData['data']?['refreshToken'];

        if (newAccessToken != null) {
          await TokenService.saveLoginToken(newAccessToken);

          // Update refresh token if provided
          if (newRefreshToken != null) {
            await TokenService.saveRefreshToken(newRefreshToken);
          }

          return {
            'success': true,
            'accessToken': newAccessToken,
          };
        }
      }

      // If refresh failed, clear tokens and require login
      TokenService.logout();
      return {
        'success': false,
        'message': 'Token refresh failed',
        'requiresLogin': true,
      };
    } catch (e) {
      print('Token refresh error: $e');
      TokenService.logout();
      return {
        'success': false,
        'message': 'Network error during token refresh',
        'requiresLogin': true,
      };
    }
  }

  // Get valid access token (refresh if needed)
  static Future<String?> getValidAccessToken() async {
    final accessToken = TokenService.getLoginToken();

    if (accessToken == null) {
      print('No access token found');
      return null;
    }

    // Check if token is expired
    if (_isTokenExpired(accessToken)) {
      print('Access token expired, attempting refresh...');
      final refreshResult = await refreshAccessToken();

      if (refreshResult['success']) {
        return refreshResult['accessToken'];
      } else {
        print('Token refresh failed: ${refreshResult['message']}');
        return null;
      }
    }

    return accessToken;
  }

  // Update Profile API with multipart form data
  static Future<Map<String, dynamic>> updateProfile({required String fullName, required String gender, File? profileImage,}) async {
    try {
      final token = await getValidAccessToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'Authentication required',
          'requiresLogin': true,
        };
      }

      var request = http.MultipartRequest(
        'PATCH',
        Uri.parse('$baseUrl/users/update-profile'),
      );

      // Add headers
      request.headers.addAll(_createMultipartAuthHeaders(token));

      // Add text fields
      request.fields['fullName'] = fullName;
      request.fields['gender'] = gender;

      // Add file if provided with proper content type
      if (profileImage != null) {
        // Get file extension
        String fileName = profileImage.path.split('/').last;
        String fileExtension = fileName.split('.').last.toLowerCase();

        // Determine content type based on extension
        String contentType;
        switch (fileExtension) {
          case 'jpg':
          case 'jpeg':
            contentType = 'image/jpeg';
            break;
          case 'png':
            contentType = 'image/png';
            break;
          case 'gif':
            contentType = 'image/gif';
            break;
          case 'webp':
            contentType = 'image/webp';
            break;
          default:
            contentType = 'image/jpeg'; // Default fallback
        }

        var multipartFile = await http.MultipartFile.fromPath(
          'file', // Make sure this matches your backend expectation
          profileImage.path,
          filename: fileName,
          contentType: MediaType.parse(contentType),
        );

        request.files.add(multipartFile);
        print('Profile image added to request: ${profileImage.path}');
        print('Content-Type: $contentType');
        print('Filename: $fileName');
      }

      print('Sending update profile request...');
      print('Fields: ${request.fields}');
      print('Files: ${request.files.length}');

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Update Profile Status Code: ${response.statusCode}');
      print('Update Profile Response Body: ${response.body}');

      // Handle token expiry
      if (response.statusCode == 401) {
        print('Received 401, attempting token refresh...');
        final refreshResult = await refreshAccessToken();

        if (refreshResult['success']) {
          // Retry the request with new token
          return await updateProfile(
            fullName: fullName,
            gender: gender,
            profileImage: profileImage,
          );
        } else {
          return {
            'success': false,
            'message': 'Authentication failed',
            'requiresLogin': true,
          };
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = json.decode(response.body);

        // Return the server response directly instead of wrapping it
        return responseData;

      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Profile update failed',
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      print('Update profile error: $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Generic authenticated request method
  static Future<Map<String, dynamic>> makeAuthenticatedRequest({required String method, required String endpoint, Map<String, dynamic>? body, bool retryOnTokenExpiry = true,}) async {
    final token = await getValidAccessToken();
    if (token == null) {
      return {
        'success': false,
        'message': 'Authentication required',
        'requiresLogin': true,
      };
    }

    try {
      http.Response response;
      final headers = _createAuthHeaders(token);

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(Uri.parse('$baseUrl$endpoint'), headers: headers);
          break;
        case 'POST':
          response = await http.post(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          );
          break;
        case 'PUT':
          response = await http.put(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          );
          break;
        case 'DELETE':
          response = await http.delete(Uri.parse('$baseUrl$endpoint'), headers: headers);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      print('$method $endpoint Status Code: ${response.statusCode}');
      print('$method $endpoint Response Body: ${response.body}');

      // Handle token expiry
      if (response.statusCode == 401 && retryOnTokenExpiry) {
        print('Received 401, attempting token refresh...');
        final refreshResult = await refreshAccessToken();

        if (refreshResult['success']) {
          // Retry the request with new token
          return await makeAuthenticatedRequest(
            method: method,
            endpoint: endpoint,
            body: body,
            retryOnTokenExpiry: false, // Prevent infinite retry loop
          );
        } else {
          return {
            'success': false,
            'message': 'Authentication failed',
            'requiresLogin': true,
          };
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'data': json.decode(response.body),
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Request failed',
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      print('Authenticated request error: $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Login API
  static Future<Map<String, dynamic>> loginUser(Map<String, dynamic> loginData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(loginData),
      );

      print('Login Status Code: ${response.statusCode}');
      print('Login Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': json.decode(response.body),
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      print('Login error: $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Signup API
  static Future<Map<String, dynamic>> registerUser(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/otp/signup-initiate'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(userData),
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        if (responseData['success'] == true) {
          return {
            'success': true,
            'data': responseData,
          };
        } else {
          return {
            'success': false,
            'message': responseData['message'] ?? 'Registration failed',
            'errorSources': responseData['errorSources'],
          };
        }
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Registration failed',
          'errorSources': errorData['errorSources'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Verify Signup OTP API
  static Future<Map<String, dynamic>> verifyOtp(String otp, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/otp/signup-verify'),
        headers: {
          'Content-Type': 'application/json',
          'token': token.trim(),
        },
        body: json.encode({'otp': otp}),
      );

      print('Verify OTP Status Code: ${response.statusCode}');
      print('Verify OTP Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        if (responseData['success'] == true) {
          return {
            'success': true,
            'data': responseData,
          };
        } else {
          return {
            'success': false,
            'message': responseData['message'] ?? 'OTP verification failed',
          };
        }
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'OTP verification failed',
        };
      }
    } catch (e) {
      print('Verify OTP error: $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Forgot Password
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/otp/forgot-password'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({'email': email}),
      );

      print('Forgot Password Status: ${response.statusCode}');
      print('Forgot Password Response: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        return {
          'success': true,
          'message': responseData['message'] ?? 'Email sent successfully',
          'data': responseData['data'],
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to send email',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Verify OTP Forgot Password
  static Future<Map<String, dynamic>> verifyForgotPasswordOTP(String otp) async {
    try {
      String? resetToken = TokenService.getResetPasswordToken();

      if (resetToken == null || resetToken.isEmpty) {
        return {
          'success': false,
          'message': 'Reset session expired. Please request forgot password again.',
        };
      }

      final response = await http.post(
        Uri.parse('$baseUrl/otp/forgot-password/verify'),
        headers: {
          'Content-Type': 'application/json',
          'token': resetToken.trim(),
        },
        body: json.encode({'otp': otp}),
      );

      print('Verify Forgot Password OTP Status: ${response.statusCode}');
      print('Verify Forgot Password OTP Response: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        if (responseData['success'] == true) {
          // Update reset password token if new one is provided
          if (responseData['data']?['token'] != null) {
            TokenService.saveResetPasswordToken(responseData['data']['token']);
          }

          return {
            'success': true,
            'message': responseData['message'] ?? 'OTP verified successfully',
            'data': responseData,
          };
        } else {
          return {
            'success': false,
            'message': responseData['message'] ?? 'OTP verification failed',
          };
        }
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'OTP verification failed',
        };
      }
    } catch (e) {
      print('Verify Forgot Password OTP error: $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // resend signup OTP
  static Future<Map<String, dynamic>> resendOtp(String email) async {
    try {
      final signupToken = TokenService.getSignupToken();

      if (signupToken == null || signupToken.isEmpty) {
        return {
          'success': false,
          'message': 'Token missing or session expired. Please register again.',
        };
      }

      final response = await http.post(
        Uri.parse('$baseUrl/otp/signup/resend'),
        headers: {
          'Content-Type': 'application/json',
          'token': signupToken.trim(),
        },
        body: json.encode({'email': email}),
      );

      print('Resend OTP Status: ${response.statusCode}');
      print('Resend OTP Response: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        // Optional: save new token if present in response
        if (responseData['data']?['token'] != null) {
          TokenService.saveSignupToken(responseData['data']['token']);
        }

        return {
          'success': true,
          'message': responseData['message'] ?? 'OTP sent successfully',
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to send OTP',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Reset Password API
  static Future<Map<String, dynamic>> resetPassword({required String newPassword, required String confirmPassword,}) async {
    try {
      String? resetToken = TokenService.getResetPasswordToken();

      if (resetToken == null || resetToken.isEmpty) {
        return {
          'success': false,
          'message': 'Reset session expired. Please request forgot password again.',
        };
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/auth/reset-password'),
        headers: {
          'Content-Type': 'application/json',
          'token': resetToken.trim(),
        },
        body: json.encode({
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        }),
      );

      print('Reset Password Status: ${response.statusCode}');
      print('Reset Password Response: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);

        if (responseData['success'] == true) {
          TokenService.clearResetPasswordToken();

          return {
            'success': true,
            'message': responseData['message'] ?? 'Password reset successfully',
            'data': responseData,
          };
        } else {
          return {'success': false, 'message': responseData['message'] ?? 'Password reset failed',};
        }
      } else {
        final errorData = json.decode(response.body);
        return {'success': false, 'message': errorData['message'] ?? 'Password reset failed',};
      }
    } catch (e) {
      print('Reset Password error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}',};
    }
  }

  // Change Password API
  static Future<Map<String, dynamic>> changePassword({required String oldPassword, required String newPassword, required String confirmPassword,}) async {
    try {
      final token = await getValidAccessToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'Authentication required',
          'requiresLogin': true,
        };
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/auth/change-password'),
        headers: _createAuthHeaders(token),
        body: json.encode({
          'oldPassword': oldPassword,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        }),
      );

      print('Change Password Status Code: ${response.statusCode}');
      print('Change Password Response Body: ${response.body}');

      // Handle token expiry
      if (response.statusCode == 401) {
        print('Received 401, attempting token refresh...');
        final refreshResult = await refreshAccessToken();

        if (refreshResult['success']) {
          // Retry the request with new token
          return await changePassword(
            oldPassword: oldPassword,
            newPassword: newPassword,
            confirmPassword: confirmPassword,
          );
        } else {
          return {
            'success': false,
            'message': 'Authentication failed',
            'requiresLogin': true,
          };
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'message': responseData['message'] ?? 'Password changed successfully',
          'data': responseData,
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Password change failed',
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      print('Change password error: $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // method for Facebook login
  static Future<Map<String, dynamic>> post(String url, {Map<String, dynamic>? data}) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': responseData,
          'statusCode': response.statusCode,
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Request failed',
          'statusCode': response.statusCode,
          'data': responseData,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
        'statusCode': 0,
      };
    }
  }

  // specific method for Facebook login
  static Future<Map<String, dynamic>> facebookLogin(String accessToken) async {
    const String url = 'https://glimmcatcher-backend.onrender.com/api/v1/auth/facebook';

    return await post(url, data: {
      'accessToken': accessToken,
    });
  }
}