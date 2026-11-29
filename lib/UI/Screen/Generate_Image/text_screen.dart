import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/text_screen_controller.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_borders/input_borders/gradient_outline_input_border.dart';

class TextScreen extends GetView<TextScreenController> {
  const TextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Text',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(height / 72),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: height / 72),
                  Text(
                    'Enter Title',
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w600,
                      fontSize: height / 46,
                    ),
                  ),
                  SizedBox(height: height / 72),
                  TextFormField(
                    controller: controller.titleController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: controller.validateTitle,
                    maxLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Enter title here',
                      enabledBorder: GradientOutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: AppColors.gradiantColors,
                        ),
                        width: 1,
                      ),
                      focusedBorder: GradientOutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: AppColors.gradiantColors,
                        ),
                        width: 2,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.red, width: 1),
                      ),
                    ),
                  ),
                  SizedBox(height: height / 52),
                  Text(
                    'Enter Text',
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w600,
                      fontSize: height / 46,
                    ),
                  ),
                  SizedBox(height: height / 72),
                  TextFormField(
                    controller: controller.textController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    keyboardType: TextInputType.multiline,
                    validator: controller.validateText,
                    maxLines: 6,
                    decoration: InputDecoration(
                      hintText: 'Type your content here',
                      enabledBorder: GradientOutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: AppColors.gradiantColors,
                        ),
                        width: 1,
                      ),
                      focusedBorder: GradientOutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: AppColors.gradiantColors,
                        ),
                        width: 2,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.red, width: 1),
                      ),
                    ),
                  ),
                  SizedBox(height: height / 48),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value ? null : controller.saveText,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: controller.isLoading.value
                          ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Saving...',
                            style: TextStyle(fontSize: height / 46),
                          ),
                        ],
                      )
                          : Text(
                        'Save',
                        style: TextStyle(fontSize: height / 46),
                      ),
                    )),
                  ),
                  SizedBox(height: height / 24), // Extra space at bottom
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}