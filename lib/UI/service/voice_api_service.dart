import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;

class VoiceApiService {
  static Dio? _dio;
  static const String baseUrl = 'https://glimmcatcher-backend.onrender.com/api/v1';

  static void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(minutes: 5),
      receiveTimeout: const Duration(minutes: 60),
      sendTimeout: const Duration(minutes: 45),
    ));

    _dio!.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = TokenService.getLoginToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        if (kDebugMode) {
          print('[API Request] ${options.method} ${options.uri}');
          print('[Headers] ${options.headers}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          print('[API Response] Status: ${response.statusCode}');
          print('[Data] ${response.data}');
        }
        handler.next(response);
      },
      onError: (error, handler) {
        if (kDebugMode) {
          print('[API Error] ${error.type}');
          print('[Message] ${error.message}');
          if (error.response != null) {
            print('[Status Code] ${error.response!.statusCode}');
            print('[Response Data] ${error.response!.data}');
          }
        }
        handler.next(error);
      },
    ));
  }

  static Future<VoiceResponse> uploadVoice({
    required String title,
    required File audioFile,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      String fileExtension = path.extension(audioFile.path).toLowerCase();

      // Get proper content type and filename
      final fileInfo = _getFileInfo(audioFile, fileExtension);

      if (kDebugMode) {
        print('[Upload Info] Original file: ${audioFile.path}');
        print('[Upload Info] File extension: $fileExtension');
        print('[Upload Info] Content type: ${fileInfo.contentType}');
        print('[Upload Info] Filename: ${fileInfo.filename}');
        print('[Upload Info] File size: ${await audioFile.length()} bytes');
      }

      final formData = FormData.fromMap({
        'title': title,
        'file': await MultipartFile.fromFile(
          audioFile.path,
          filename: fileInfo.filename,
          contentType: fileInfo.contentType,
        ),
      });

      final response = await _dio!.post(
        '/wallet/create-voices',
        data: formData,
        onSendProgress: onSendProgress,
      );

      return VoiceResponse.fromJson(response.data);
    } on DioException catch (e) {
      return VoiceResponse.fromDioError(e);
    } catch (e) {
      return VoiceResponse(
        success: false,
        message: 'Unexpected error: $e',
      );
    }
  }

  static FileInfo _getFileInfo(File file, String extension) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    switch (extension) {
      case '.m4a':
        return FileInfo(
          contentType: MediaType('audio', 'm4a'),
          filename: 'voice_$timestamp.m4a',
        );
      case '.mp3':
        return FileInfo(
          contentType: MediaType('audio', 'mpeg'),
          filename: 'voice_$timestamp.mp3',
        );
      case '.wav':
        return FileInfo(
          contentType: MediaType('audio', 'wav'),
          filename: 'voice_$timestamp.wav',
        );
      case '.aac':
        return FileInfo(
          contentType: MediaType('audio', 'aac'),
          filename: 'voice_$timestamp.aac',
        );
      case '.ogg':
        return FileInfo(
          contentType: MediaType('audio', 'ogg'),
          filename: 'voice_$timestamp.ogg',
        );
      case '.flac':
        return FileInfo(
          contentType: MediaType('audio', 'flac'),
          filename: 'voice_$timestamp.flac',
        );
      default:
      // Default to mp3 for unknown extensions
        return FileInfo(
          contentType: MediaType('audio', 'mpeg'),
          filename: 'voice_$timestamp.mp3',
        );
    }
  }
}

class FileInfo {
  final MediaType contentType;
  final String filename;

  FileInfo({
    required this.contentType,
    required this.filename,
  });
}

class VoiceResponse {
  final bool success;
  final String message;
  final dynamic data;

  VoiceResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory VoiceResponse.fromJson(Map<String, dynamic> json) {
    return VoiceResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? 'No message',
      data: json['data'],
    );
  }

  factory VoiceResponse.fromDioError(DioException e) {
    String message = 'Network error';

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Connection timeout';
        break;
      case DioExceptionType.sendTimeout:
        message = 'Send timeout';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Receive timeout';
        break;
      case DioExceptionType.badResponse:
        if (e.response != null) {
          final statusCode = e.response!.statusCode;
          final responseData = e.response!.data;

          if (statusCode == 401) {
            message = 'Authentication failed';
          } else if (statusCode == 413) {
            message = 'File too large';
          } else if (statusCode == 400) {
            message = 'Bad request';
          } else if (statusCode == 500) {
            message = 'Server error';
          } else {
            message = responseData is Map<String, dynamic>
                ? responseData['message'] ?? 'Server error'
                : 'Server error';
          }
        }
        break;
      case DioExceptionType.cancel:
        message = 'Request cancelled';
        break;
      case DioExceptionType.connectionError:
        message = 'Connection error';
        break;
      case DioExceptionType.unknown:
        message = 'Unknown error';
        break;
      case DioExceptionType.badCertificate:
        message = 'Certificate error';
        break;
    }

    return VoiceResponse(
      success: false,
      message: message,
    );
  }
}