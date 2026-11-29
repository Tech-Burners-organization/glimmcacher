import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/generate_image_video_controller.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_borders/input_borders/gradient_outline_input_border.dart';
import 'package:image_picker/image_picker.dart';

class GenerateImageVideoScreen extends GetView<GenerateImageVideoController> {
  const GenerateImageVideoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Image/Video',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: EdgeInsets.all(height / 72),
          child: SingleChildScrollView(
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: height / 72),
                  Text('Enter Title',
                      style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w600,
                          fontSize: height / 46)),
                  SizedBox(height: height / 72),
                  TextFormField(
                    controller: controller.titleController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) =>
                    value!.isEmpty ? 'Please type' : null,
                    maxLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Type anything',
                      enabledBorder: GradientOutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                            colors: AppColors.gradiantColors),
                        width: 1,
                      ),
                    ),
                  ),
                  SizedBox(height: height / 48),
                  Text('Descriptions',
                      style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w600,
                          fontSize: height / 46)),
                  SizedBox(height: height / 72),
                  TextFormField(
                    controller: controller.descriptionController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) =>
                    value!.isEmpty ? 'Please type' : null,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Type anything',
                      enabledBorder: GradientOutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                            colors: AppColors.gradiantColors),
                        width: 1,
                      ),
                    ),
                  ),
                  SizedBox(height: height / 48),
                  Text('Upload',
                      style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w600,
                          fontSize: height / 46)),
                  SizedBox(height: height / 200),
                  Obx(() => controller.image.value != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      controller.image.value!,
                      fit: BoxFit.fill,
                      height: height / 2.5,
                      width: width,
                    ),
                  )
                      : _uploadPlaceholder(height, context)),
                  SizedBox(height: height / 48),
                  _captureButton(height, context),
                  SizedBox(height: height / 48),
                  Obx(() => ElevatedButton(
                    onPressed: controller.isLoading.value ? null : controller.save,
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: controller.isLoading.value
                          ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: height / 50,
                            height: height / 50,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Uploading...',
                            style: GoogleFonts.urbanist(
                                fontSize: height / 46,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      )
                          : Text(
                        'Save',
                        style: GoogleFonts.urbanist(
                            fontSize: height / 46,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _uploadPlaceholder(double height, BuildContext context) {
    return DottedBorder(
      borderType: BorderType.RRect,
      radius: const Radius.circular(8),
      padding: EdgeInsets.all(height / 200),
      color: Colors.black,
      strokeWidth: 1,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: SizedBox(
          height: height / 8,
          width: double.infinity,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: height / 16,
                  width: height / 16,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(AssetPath.downloadLight),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
                Text(
                  'Drop your image here, or browse jpg, png are allowed',
                  style: TextStyle(fontSize: height / 68),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _captureButton(double height, BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () => _showImageSourceDialog(context),
        child: DottedBorder(
          borderType: BorderType.RRect,
          radius: const Radius.circular(50),
          padding: const EdgeInsets.all(6),
          color: AppColors.themeColor,
          strokeWidth: 1,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(50)),
            child: SizedBox(
              height: height / 24,
              width: double.infinity,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Capture',
                        style: TextStyle(
                            fontSize: height / 50, color: Colors.grey)),
                    const SizedBox(width: 4),
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: AppColors.gradiantColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: const Icon(Icons.camera_alt_outlined,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showImageSourceDialog(BuildContext context) {
    Get.dialog(AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      content: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            onPressed: () => controller.pickImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt, size: 40),
          ),
          IconButton(
            onPressed: () => controller.pickImage(ImageSource.gallery),
            icon: const Icon(Icons.photo_library, size: 40),
          ),
        ],
      ),
    ));
  }
}
