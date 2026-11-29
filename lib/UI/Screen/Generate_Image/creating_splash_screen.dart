import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/generate_ai_controller.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:google_fonts/google_fonts.dart';

class CreatingSplashScreen extends StatefulWidget {
  const CreatingSplashScreen({super.key});

  @override
  State<CreatingSplashScreen> createState() => _CreatingSplashScreenState();
}

class _CreatingSplashScreenState extends State<CreatingSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final GenerateAiController controller = Get.find();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _listenToLoadingState();
  }

  void _listenToLoadingState() {
    ever(controller.isLoading, (bool isLoading) {
      if (!isLoading) {
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;

    return WillPopScope(
      onWillPop: () async {
        return !controller.isLoading.value;
      },
      child: SafeArea(
        child: Scaffold(
          backgroundColor: const Color(0xFF585574),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated loading indicator
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _controller.value * 6.2832,
                      child: child,
                    );
                  },
                  child: Container(
                    height: height / 12,
                    width: height / 12,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      image: DecorationImage(
                        image: AssetImage(AssetPath.ellipse),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height / 40),

                Obx(() => Text(
                  controller.isLoading.value ? 'Creating...' : 'Processing...',
                  style: GoogleFonts.urbanist(
                    color: Colors.white,
                    fontSize: height / 46,
                    fontWeight: FontWeight.w700,
                  ),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}