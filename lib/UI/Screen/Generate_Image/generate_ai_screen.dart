import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/generate_ai_controller.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_borders/input_borders/gradient_outline_input_border.dart';


class GenerateAiScreen extends GetView<GenerateAiController> {
  const GenerateAiScreen({super.key});

  @override
  Widget build(BuildContext context) {

    double height = MediaQuery.of(context).size.height;
    // double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'AI Generate',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: EdgeInsets.all(height / 72),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: height / 72),
                Text(
                  'Enter prompt',
                  style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w600, fontSize: height / 46),
                ),
                SizedBox(height: height / 72),
                TextFormField(
                  controller: controller.promptController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.text,
                  validator: controller.validatePrompt,
                  maxLines: 7,
                  decoration: InputDecoration(
                    hintText: 'Type anything',
                    enabledBorder: GradientOutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        gradient:
                        LinearGradient(colors: AppColors.gradiantColors),
                        width: 1),
                  ),
                ),
                SizedBox(
                  height: height / 48,
                ),
                ElevatedButton(
                  onPressed: controller.generateImage,
                  child: Text(
                    'Generate',
                    style: TextStyle(fontSize: height / 46),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}