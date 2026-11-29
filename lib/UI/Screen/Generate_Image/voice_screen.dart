import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_borders/input_borders/gradient_outline_input_border.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/voice_controller.dart';

class VoiceScreen extends GetView<VoiceController> {
  VoiceScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Text(
            'Voice',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(height / 72),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: height / 100),
                        Text('Enter Title', style: _titleStyle(height)),
                        SizedBox(height: height / 100),
                        _buildTitleField(height),
                        SizedBox(height: height / 48),
                        Text('Record Voice', style: _titleStyle(height)),
                        SizedBox(height: height / 100),
                        _voiceSection(height),
                        SizedBox(height: height / 48),
                        Text('Or Upload Audio File', style: _titleStyle(height)),
                        SizedBox(height: height / 100),
                        _buildFileUploadSection(height),
                        SizedBox(height: height / 48),
                        _buildSubmitButton(height),
                        SizedBox(height: height / 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _voiceSection(double height) {
    return Center(
      child: Column(
        children: [
          GetBuilder<VoiceController>(
            id: 'voice_button',
            builder: (controller) {
              return InkWell(
                onTap: () {
                  if (controller.isRecording.value) {
                    controller.stopRecording();
                  } else {
                    FocusScope.of(Get.context!).unfocus();
                    controller.startRecording();
                  }
                },
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: controller.isRecording.value
                        ? AppColors.themeColor.withOpacity(0.8)
                        : AppColors.themeColor,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.themeColor.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          image: DecorationImage(
                            image: AssetImage(AssetPath.frame1000003796),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      if (controller.isRecording.value)
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            color: Colors.black.withOpacity(0.3),
                          ),
                          child: const Icon(
                            Icons.mic,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          SizedBox(height: height / 50),
          Obx(() => Text(
            controller.isRecording.value ? 'Recording...' : 'Tap to record voice',
            style: GoogleFonts.urbanist(
              fontSize: height / 60,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          )),
          SizedBox(height: height / 100),
          Obx(() => controller.selectedFile.value.isNotEmpty
              ? Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    controller.selectedFile.value,
                    style: GoogleFonts.urbanist(
                      fontSize: height / 65,
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: () => controller.resetForm(),
                  child: Icon(
                    Icons.clear,
                    size: 18,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          )
              : const SizedBox()),
        ],
      ),
    );
  }

  Widget _buildFileUploadSection(double height) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            FocusScope.of(Get.context!).unfocus();
            controller.pickFile();
          },
          child: Container(
            width: double.infinity,
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Color(0xFFDB92FE), width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Obx(() => Text(
                    controller.selectedFile.value.isEmpty
                        ? 'Upload Audio File (MP3, WAV, AAC, M4A, FLAC, OGG)'
                        : controller.selectedFile.value,
                    style: GoogleFonts.urbanist(
                      fontSize: height / 52,
                      color: controller.selectedFile.value.isEmpty
                          ? Colors.grey[600]
                          : Colors.black,
                    ),
                    overflow: TextOverflow.ellipsis,
                  )),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Obx(() => controller.selectedFile.value.isNotEmpty
                        ? InkWell(
                      onTap: () => controller.clearSelectedFile(),
                      child: Icon(
                        Icons.clear,
                        color: Colors.red,
                        size: 20,
                      ),
                    )
                        : const SizedBox()),
                    if (controller.selectedFile.value.isNotEmpty)
                      SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.upload_rounded, color: Color(0xFFDB92FE)),
                      onPressed: () {
                        FocusScope.of(Get.context!).unfocus();
                        controller.pickFile();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: height / 100),
        Text(
          'Supported formats: MP3, WAV, AAC, FLAC, OGG (Max 50MB)',
          style: GoogleFonts.urbanist(
            fontSize: height / 80,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSubmitButton(double height) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: Obx(() => ElevatedButton(
        onPressed: controller.isLoading.value
            ? null
            : () {
          FocusScope.of(Get.context!).unfocus();
          controller.saveForm(_formKey);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFFDB92FE),
          disabledBackgroundColor: Colors.grey[400],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: controller.isLoading.value
            ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                value: controller.uploadProgress.value > 0
                    ? controller.uploadProgress.value
                    : null,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 2,
              ),
            ),
            SizedBox(width: 12),
            Flexible(
              child: Text(
                controller.uploadProgress.value > 0 && controller.uploadProgress.value < 1.0
                    ? '${controller.loadingMessage.value} - ${(controller.uploadProgress.value * 100).toInt()}%'
                    : controller.loadingMessage.value,
                style: GoogleFonts.urbanist(
                  fontSize: height / 65,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        )
            : Text(
          'Create Voice',
          style: GoogleFonts.urbanist(
            fontSize: height / 45,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      )),
    );
  }

  Widget _buildTitleField(double height) {
    return TextFormField(
      controller: controller.titleController,
      focusNode: controller.titleFocusNode,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter title';
        }
        if (value.trim().length < 3) {
          return 'Title must be at least 3 characters long';
        }
        return null;
      },
      maxLines: 1,
      decoration: _inputDecoration('Enter title'),
      onFieldSubmitted: (value) {
        controller.titleFocusNode.unfocus();
      },
      onTap: () {
        if (!controller.titleFocusNode.hasFocus) {
          controller.titleFocusNode.requestFocus();
        }
      },
    );
  }

  TextStyle _titleStyle(double height) => GoogleFonts.urbanist(
    fontWeight: FontWeight.w600,
    fontSize: height / 46,
  );

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.urbanist(
        color: Colors.grey[600],
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      enabledBorder: GradientOutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(colors: AppColors.gradiantColors),
        width: 1,
      ),
      focusedBorder: GradientOutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(colors: AppColors.gradiantColors),
        width: 2,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }
}