import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Subscription/controller/subscription_controller.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SubscriptionController controller = Get.put(SubscriptionController());

    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromARGB(255, 217, 179, 234),
          title: Text(
            'Subscriptions',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.subscriotionGradiantrColor,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(height / 72),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: height / 24),
                  SvgPicture.asset(
                    AssetPath.splashScreenLogo,
                    width: 80,
                  ),
                  SizedBox(height: height / 80),
                  SizedBox(
                    width: width / 1.8,
                    child: Text(
                      'Unlock the most powerful AI research assistant',
                      style: GoogleFonts.urbanist(
                        fontSize: height / 46,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: height / 30),
                  _buildFeatureRow('Unlock AI generate image', height, width),
                  SizedBox(height: height / 160),
                  _buildFeatureRow('Pro support from our team', height, width),
                  SizedBox(height: height / 160),
                  _buildFeatureRow('Early access to new features', height, width),
                  SizedBox(height: height / 30),
                  _buildPackageSection(controller, height, width),
                  SizedBox(height: height / 20),
                  Obx(() => GradientElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.handleSubscription(),
                    text: controller.isLoading.value ? 'Processing...' : 'Subscribe',
                    isRowButton: false,
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPackageSection(SubscriptionController controller, double height, double width) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Monthly Plan
        Obx(() => GestureDetector(
          onTap: controller.selectMonthly,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: height / 4.5,
                width: width / 2.2,
                decoration: BoxDecoration(
                  border: GradientBoxBorder(
                    gradient: LinearGradient(
                      colors: controller.isMonthly.value
                          ? AppColors.gradiantColors
                          : [Colors.grey, Colors.grey],
                    ),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: EdgeInsets.all(height / 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GradientText(
                            'Monthly',
                            style: GoogleFonts.urbanist(
                                fontSize: height / 36,
                                fontWeight: FontWeight.w400),
                            colors: controller.isMonthly.value
                                ? AppColors.gradiantColors
                                : [Colors.black, Colors.black],
                          ),
                          GradientText(
                            '\$20.00',
                            style: GoogleFonts.urbanist(
                                fontSize: height / 30,
                                fontWeight: FontWeight.w800),
                            colors: controller.isMonthly.value
                                ? AppColors.gradiantColors
                                : [Colors.black, Colors.black],
                          ),
                        ],
                      ),
                      GradientText(
                        'Select your plan',
                        style: GoogleFonts.urbanist(
                            fontSize: height / 50, fontWeight: FontWeight.w400),
                        colors: controller.isMonthly.value
                            ? AppColors.gradiantColors
                            : [Colors.black, Colors.black],
                      ),
                    ],
                  ),
                ),
              ),
              if (controller.isMonthly.value)
                Positioned(
                  top: -10,
                  right: 0,
                  child: Container(
                    height: height / 30,
                    width: height / 30,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: AppColors.gradiantColors,
                      ),
                    ),
                    child: Icon(Icons.done, color: Colors.white),
                  ),
                ),
            ],
          ),
        )),

        // Yearly Plan
        Obx(() => GestureDetector(
          onTap: controller.selectYearly,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: height / 4.5,
                width: width / 2.2,
                decoration: BoxDecoration(
                  border: GradientBoxBorder(
                    gradient: LinearGradient(
                      colors: controller.isYearly.value
                          ? AppColors.gradiantColors
                          : [Colors.grey, Colors.grey],
                    ),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: EdgeInsets.all(height / 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GradientText(
                            'Yearly',
                            style: GoogleFonts.urbanist(
                                fontSize: height / 36,
                                fontWeight: FontWeight.w400),
                            colors: controller.isYearly.value
                                ? AppColors.gradiantColors
                                : [Colors.black, Colors.black],
                          ),
                          GradientText(
                            '\$200.00',
                            style: GoogleFonts.urbanist(
                                fontSize: height / 30,
                                fontWeight: FontWeight.w800),
                            colors: controller.isYearly.value
                                ? AppColors.gradiantColors
                                : [Colors.black, Colors.black],
                          ),
                        ],
                      ),
                      GradientText(
                        'Select your plan',
                        style: GoogleFonts.urbanist(
                            fontSize: height / 50, fontWeight: FontWeight.w400),
                        colors: controller.isYearly.value
                            ? AppColors.gradiantColors
                            : [Colors.grey, Colors.black],
                      ),
                    ],
                  ),
                ),
              ),
              if (controller.isYearly.value)
                Positioned(
                  top: -10,
                  right: 0,
                  child: Container(
                    height: height / 30,
                    width: height / 30,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: AppColors.gradiantColors,
                      ),
                    ),
                    child: Icon(Icons.done, color: Colors.white),
                  ),
                ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildFeatureRow(String name, double height, double width) {
    return Row(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: AppColors.gradiantColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Icon(
            Icons.done,
            color: Colors.white,
          ),
        ),
        SizedBox(width: 4),
        Text(
          name,
          style: TextStyle(
            fontSize: height / 50,
            color: Color(0xFFDB92FE),
          ),
        ),
      ],
    );
  }
}