import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart'; // Alternative to flutter_sound
import 'package:glimmcatcher/UI/service/voice_api_service.dart';

class VoiceController extends GetxController {
  // State variables
  final RxBool isRecording = false.obs;
  final RxBool isLoading = false.obs;
  final RxDouble uploadProgress = 0.0.obs;
  final RxString selectedFile = ''.obs;
  final RxString loadingMessage = 'Processing...'.obs;
  final RxString recordingStatus = 'Ready to record'.obs;

  // Audio recording using record package
  final AudioRecorder _audioRecorder = AudioRecorder();
  String? recordFilePath;

  // File references
  File? recordedFile;
  File? selectedAudioFile;

  // Controllers
  final TextEditingController titleController = TextEditingController();
  final FocusNode titleFocusNode = FocusNode();

  @override
  void onInit() {
    VoiceApiService.initialize();
    super.onInit();
  }

  @override
  void onClose() {
    _audioRecorder.dispose();
    titleFocusNode.dispose();
    titleController.dispose();
    super.onClose();
  }

  Future<bool> _checkPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  // VoiceController এর startRecording method টা এভাবে update করুন:
  Future<void> startRecording() async {
    try {
      if (isRecording.value) return;

      if (!await _checkPermission()) {
        Get.snackbar('Permission Required', 'Please allow microphone access');
        return;
      }

      // Check if recording is supported
      if (!await _audioRecorder.hasPermission()) {
        Get.snackbar('Permission Required', 'Please allow microphone access');
        return;
      }

      final directory = await getTemporaryDirectory();
      // mp3 extension ব্যবহার করুন m4a এর পরিবর্তে
      recordFilePath = '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.mp3';

      // Configure recording for mp3
      const config = RecordConfig(
        encoder: AudioEncoder.aacLc, // এটা mp3 compatible
        bitRate: 128000,
        sampleRate: 44100,
        numChannels: 1,
      );

      await _audioRecorder.start(config, path: recordFilePath!);

      isRecording.value = true;
      recordingStatus.value = 'Recording...';
      selectedFile.value = '';
      selectedAudioFile = null;
    } catch (e) {
      Get.snackbar('Error', 'Failed to start recording: $e');
    }
  }

  Future<void> stopRecording() async {
    try {
      if (!isRecording.value) return;

      final path = await _audioRecorder.stop();

      if (path != null) {
        recordedFile = File(path);
        // Verify the file exists and has content
        if (await recordedFile!.exists()) {
          final length = await recordedFile!.length();
          if (length > 0) {
            Get.snackbar('Success', 'Recording saved (${length ~/ 1024} KB)');
          } else {
            recordedFile = null;
            throw Exception('Recorded file is empty');
          }
        } else {
          recordedFile = null;
          throw Exception('Recorded file not found');
        }
      }

      isRecording.value = false;
      recordingStatus.value = 'Ready to record';
    } catch (e) {
      isRecording.value = false;
      recordingStatus.value = 'Ready to record';
      Get.snackbar('Error', 'Failed to stop recording: $e');
    }
  }

  Future<void> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        selectedFile.value = result.files.first.name;
        selectedAudioFile = File(result.files.first.path!);
        recordedFile = null;
        isRecording.value = false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick file: $e');
    }
  }

  Future<void> saveForm(GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return;

    final fileToUpload = recordedFile ?? selectedAudioFile;
    if (fileToUpload == null) {
      Get.snackbar('Error', 'Please record or select an audio file');
      return;
    }

    try {
      final fileSize = await fileToUpload.length();
      if (fileSize == 0) {
        Get.snackbar('Error', 'The audio file is empty');
        return;
      }
      if (fileSize > 50 * 1024 * 1024) { // 50MB limit
        Get.snackbar('Error', 'File size exceeds 50MB limit');
        return;
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not verify file: $e');
      return;
    }

    print('File path: ${fileToUpload.path}');
    print('File size: ${await fileToUpload.length()} bytes');
    print('File extension: ${path.extension(fileToUpload.path)}');

    isLoading.value = true;
    loadingMessage.value = 'Uploading...';

    try {
      final response = await VoiceApiService.uploadVoice(
        title: titleController.text,
        audioFile: fileToUpload,
        onSendProgress: (sent, total) {
          uploadProgress.value = sent / total;
          loadingMessage.value = 'Uploading ${(uploadProgress.value * 100).toInt()}%';
        },
      );

      if (response.success) {
        Get.snackbar('Success', response.message);
        resetForm();
      } else {
        Get.snackbar('Error', response.message);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload: $e');
    } finally {
      isLoading.value = false;
      loadingMessage.value = 'Processing...';
    }
  }

  void resetForm() {
    titleController.clear();
    isRecording.value = false;
    selectedFile.value = '';
    recordedFile = null;
    selectedAudioFile = null;
    uploadProgress.value = 0.0;
    recordingStatus.value = 'Ready to record';
  }
  void clearSelectedFile() {
    selectedFile.value = '';
    selectedAudioFile = null;
    recordedFile = null;
    isRecording.value = false;
  }
}