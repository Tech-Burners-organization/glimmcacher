import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/generate_ai_controller.dart';
import 'package:glimmcatcher/UI/Screen/Home/main_bottom_navbar_screen.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:typed_data';

class ResultGenerateAiScreen extends GetView<GenerateAiController> {
  const ResultGenerateAiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'AI Generate',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            double screenHeight = constraints.maxHeight;
            double screenWidth = constraints.maxWidth;
            bool isLandscape = screenWidth > screenHeight;

            return Padding(
              padding: EdgeInsets.all(screenHeight * 0.014),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  children: [
                    // Generated Image Container - Responsive height
                    Container(
                      height: isLandscape
                          ? screenHeight * 0.55 // 55% in landscape
                          : screenHeight * 0.45, // 45% in portrait
                      width: screenWidth,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(screenHeight * 0.014),
                        color: Colors.grey[200],
                      ),
                      child: Stack(
                        children: [
                          // Main Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(screenHeight * 0.014),
                            child: Obx(() {
                              if (controller.generatedImageUrl.value.isNotEmpty) {
                                return CachedNetworkImage(
                                  imageUrl: controller.generatedImageUrl.value,
                                  fit: BoxFit.cover,
                                  width: screenWidth,
                                  height: isLandscape ? screenHeight * 0.55 : screenHeight * 0.45,
                                  httpHeaders: const {
                                    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
                                  },
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[300],
                                    child: Center(
                                      child: SizedBox(
                                        width: screenHeight * 0.04,
                                        height: screenHeight * 0.04,
                                        child: const CircularProgressIndicator(),
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) {
                                    print('Image load error: $error');
                                    print('Failed URL: $url');

                                    // Try the alternative URL if available
                                    if (controller.openaiImageUrl.value.isNotEmpty &&
                                        url != controller.openaiImageUrl.value) {
                                      return CachedNetworkImage(
                                        imageUrl: controller.openaiImageUrl.value,
                                        fit: BoxFit.cover,
                                        width: screenWidth,
                                        height: isLandscape ? screenHeight * 0.55 : screenHeight * 0.45,
                                        httpHeaders: const {
                                          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
                                          'Accept': 'image/webp,image/apng,image/*,*/*;q=0.8',
                                        },
                                        placeholder: (context, url) => Container(
                                          color: Colors.grey[300],
                                          child: Center(
                                            child: SizedBox(
                                              width: screenHeight * 0.04,
                                              height: screenHeight * 0.04,
                                              child: const CircularProgressIndicator(),
                                            ),
                                          ),
                                        ),
                                        errorWidget: (context, url, error) => _buildErrorWidget(screenHeight, screenWidth),
                                      );
                                    }

                                    return _buildErrorWidget(screenHeight, screenWidth);
                                  },
                                );
                              } else {
                                // Fallback to asset image if no generated image
                                return Image.asset(
                                  AssetPath.women,
                                  fit: BoxFit.cover,
                                  width: screenWidth,
                                  height: isLandscape ? screenHeight * 0.55 : screenHeight * 0.45,
                                );
                              }
                            }),
                          ),

                          // Download Button - Positioned at top left
                          Positioned(
                            left: 15,
                            bottom: 15,
                            child: GestureDetector(
                              onTap: () => _downloadImage(context),
                              child: Container(
                                height: screenHeight * 0.046,
                                width: screenHeight * 0.046,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: AppColors.gradiantColors,
                                  ),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Icon(
                                  Icons.download,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: screenHeight * 0.020),

                    // Toggle Row - Fully responsive
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: isLandscape ? 4 : 3, // More space in landscape
                          child: Text(
                            'Show prompt in artwork',
                            style: GoogleFonts.urbanist(
                              color: const Color(0xFF585574),
                              fontWeight: FontWeight.w700,
                              fontSize: screenHeight * 0.023,
                            ),
                            maxLines: isLandscape ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        Obx(() => toggleButton(screenHeight, screenWidth, isLandscape)),
                      ],
                    ),

                    SizedBox(height: screenHeight * 0.010),

                    // Prompt Container - Responsive
                    Obx(() => controller.isPromptVisible.value
                        ? Container(
                      width: screenWidth,
                      constraints: BoxConstraints(
                        maxHeight: isLandscape
                            ? screenHeight * 0.15 // Smaller in landscape
                            : screenHeight * 0.12, // Bigger in portrait
                      ),
                      padding: EdgeInsets.all(screenHeight * 0.010),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(screenHeight * 0.011),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          controller.promptController.text.isNotEmpty
                              ? controller.promptController.text
                              : 'No prompt available.',
                          style: GoogleFonts.urbanist(
                            color: const Color(0xFF585574),
                            fontWeight: FontWeight.w500,
                            fontSize: screenHeight * 0.017,
                          ),
                        ),
                      ),
                    )
                        : const SizedBox.shrink()),

                    SizedBox(height: screenHeight * 0.015),

                    // Save Button - Enhanced with loading state
                    Obx(() => SizedBox(
                      width: screenWidth,
                      height: screenHeight * 0.062,
                      child: ElevatedButton(
                        onPressed: (controller.isSaving.value || !controller.canSaveImage())
                            ? null
                            : () {
                          _saveImage();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: controller.canSaveImage()
                              ? AppColors.gradiantColors.first
                              : Colors.grey,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(screenHeight * 0.07),
                          ),
                        ),
                        child: controller.isSaving.value
                            ? SizedBox(
                          width: screenHeight * 0.025,
                          height: screenHeight * 0.025,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : Text(
                          controller.canSaveImage() ? 'Save' : 'No Data to Save',
                          style: GoogleFonts.urbanist(
                            fontSize: screenHeight * 0.019,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )),

                    SizedBox(height: screenHeight * 0.012),

                    // Share Button - Enhanced with loading state
                    Obx(() => SizedBox(
                      width: screenWidth,
                      height: screenHeight * 0.062,
                      child: ElevatedButton(
                        onPressed: controller.isSharing.value ? null : () {
                          _shareImage();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.black,
                          shadowColor: Colors.transparent,
                          side: BorderSide(
                            color: Colors.black,
                            width: screenHeight * 0.0014,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(screenHeight * 0.07),
                          ),
                        ),
                        child: controller.isSharing.value
                            ? SizedBox(
                          width: screenHeight * 0.025,
                          height: screenHeight * 0.025,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                          ),
                        )
                            : Text(
                          'Share',
                          style: GoogleFonts.urbanist(
                            fontSize: screenHeight * 0.019,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )),

                    // Bottom spacing for scroll
                    SizedBox(height: screenHeight * 0.05),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget toggleButton(double screenHeight, double screenWidth, bool isLandscape) {
    final isToggled = controller.isPromptVisible.value;

    // Responsive toggle sizing based on screen dimensions
    final toggleWidth = isLandscape
        ? screenWidth * 0.08 // Smaller in landscape
        : screenWidth * 0.12; // Normal in portrait
    final toggleHeight = screenHeight * 0.035;
    final circleRadius = toggleHeight * 0.4;

    // Calculate safe positions to prevent overflow
    final circleSize = circleRadius * 2;
    final maxLeftPosition = toggleWidth - circleSize - (screenHeight * 0.006);
    final leftPosition = isToggled ? maxLeftPosition : screenHeight * 0.003;

    return SizedBox(
      width: toggleWidth,
      height: toggleHeight,
      child: GestureDetector(
        onTap: controller.togglePromptVisibility,
        child: Container(
          width: toggleWidth,
          height: toggleHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: AppColors.gradiantColors,
            ),
            borderRadius: BorderRadius.circular(screenHeight * 0.07),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                left: leftPosition,
                top: screenHeight * 0.003,
                child: CircleAvatar(
                  backgroundColor: const Color(0xFF585574),
                  radius: circleRadius,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(double screenHeight, double screenWidth) {
    return Container(
      color: Colors.grey[300],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error,
            color: Colors.red,
            size: screenHeight * 0.05,
          ),
          SizedBox(height: screenHeight * 0.011),
          Text(
            'Failed to load image',
            style: GoogleFonts.urbanist(
              color: Colors.red,
              fontWeight: FontWeight.w500,
              fontSize: screenHeight * 0.018,
            ),
          ),
          SizedBox(height: screenHeight * 0.011),
          ElevatedButton(
            onPressed: () {
              // Retry by forcing a rebuild
              controller.generatedImageUrl.refresh();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.008,
              ),
            ),
            child: Text(
              'Retry',
              style: TextStyle(fontSize: screenHeight * 0.016),
            ),
          ),
          SizedBox(height: screenHeight * 0.008),
          // Add button to check URL details
          ElevatedButton(
            onPressed: () {
              _showUrlDebugInfo(screenHeight, screenWidth);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.008,
              ),
            ),
            child: Text(
              'Debug URL',
              style: TextStyle(fontSize: screenHeight * 0.016),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageDebugDialog(BuildContext context, double screenHeight, double screenWidth) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Test Image Loading',
          style: TextStyle(fontSize: screenHeight * 0.022),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Generated URL: ${controller.generatedImageUrl.value}',
                style: TextStyle(fontSize: screenHeight * 0.016),
              ),
              SizedBox(height: screenHeight * 0.014),
              Text(
                'OpenAI URL: ${controller.openaiImageUrl.value}',
                style: TextStyle(fontSize: screenHeight * 0.016),
              ),
              SizedBox(height: screenHeight * 0.014),
              if (controller.generatedImageUrl.value.isNotEmpty)
                Container(
                  height: screenHeight * 0.25,
                  width: screenWidth * 0.6,
                  child: Image.network(
                    controller.generatedImageUrl.value,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      print('Direct image load error: $error');
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          Text(
                            'Error: $error',
                            style: TextStyle(fontSize: screenHeight * 0.014),
                          ),
                        ],
                      );
                    },
                  ),
                )
              else
                Text(
                  'No image URL available',
                  style: TextStyle(fontSize: screenHeight * 0.016),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: TextStyle(fontSize: screenHeight * 0.018),
            ),
          ),
        ],
      ),
    );
  }

  void _showUrlDebugInfo(double screenHeight, double screenWidth) {
    Get.dialog(
      AlertDialog(
        title: Text(
          'URL Debug Info',
          style: TextStyle(fontSize: screenHeight * 0.022),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Generated URL:',
                style: TextStyle(
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SelectableText(
                controller.generatedImageUrl.value,
                style: TextStyle(fontSize: screenHeight * 0.014),
              ),
              SizedBox(height: screenHeight * 0.014),
              Text(
                'OpenAI URL:',
                style: TextStyle(
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SelectableText(
                controller.openaiImageUrl.value,
                style: TextStyle(fontSize: screenHeight * 0.014),
              ),
              SizedBox(height: screenHeight * 0.014),
              Text(
                'Common issues:',
                style: TextStyle(
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '• 403 Forbidden: Check AWS S3 permissions',
                style: TextStyle(fontSize: screenHeight * 0.015),
              ),
              Text(
                '• URL expired: Generate new image',
                style: TextStyle(fontSize: screenHeight * 0.015),
              ),
              Text(
                '• CORS issues: Check server configuration',
                style: TextStyle(fontSize: screenHeight * 0.015),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Close',
              style: TextStyle(fontSize: screenHeight * 0.018),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadImage(BuildContext context) async {
    try {
      // Check if we have a valid image URL
      String imageUrl = controller.generatedImageUrl.value.isNotEmpty
          ? controller.generatedImageUrl.value
          : controller.openaiImageUrl.value;

      if (imageUrl.isEmpty) {
        _showSnackBar(context, 'No image available to download', Colors.red);
        return;
      }

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Saving image...',
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      // Check if permission is granted
      if (!await Gal.hasAccess()) {
        await Gal.requestAccess();
      }

      // Download the image from URL
      final response = await http.get(
        Uri.parse(imageUrl),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      );

      if (response.statusCode == 200) {
        final Uint8List bytes = response.bodyBytes;

        // Generate unique filename
        final timestamp = DateTime.now().millisecondsSinceEpoch;

        // Save image to gallery using Gal
        await Gal.putImageBytes(
          bytes,
          name: "glimmcatcher_ai_$timestamp",
        );

        // Close loading dialog
        Navigator.of(context).pop();

        // Show success message
        _showSnackBar(context, 'Image saved to gallery successfully!', Colors.green);
      } else {
        throw Exception('Failed to download image: ${response.statusCode}');
      }

    } catch (e) {
      // Close loading dialog if still open
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      String errorMessage = 'Failed to save image';
      if (e.toString().contains('permission')) {
        errorMessage = 'Permission denied. Please allow access to photos.';
      } else if (e.toString().contains('space')) {
        errorMessage = 'Not enough storage space';
      } else if (e.toString().contains('403')) {
        errorMessage = 'Image access forbidden. Please try generating a new image.';
      } else if (e.toString().contains('404')) {
        errorMessage = 'Image not found. Please try generating a new image.';
      }

      _showSnackBar(context, errorMessage, Colors.red);
      print('Download error: $e'); // For debugging
    }
  }

  void _showSnackBar(BuildContext context, String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.urbanist(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _saveImage() async {
    if (!controller.canSaveImage()) {
      Get.snackbar(
        'Error',
        'Missing required image data. Please generate a new image.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    try {
      bool success = await controller.saveAiImage();

      if (success) {
        Get.snackbar(
          'Success',
          'Image saved to your wallet successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        // Get.offAll(() => const MainButtonNavbarScreen());
      } else {Get.snackbar('Error',
          controller.errorMessage.value.isNotEmpty
              ? controller.errorMessage.value
              : 'Failed to save image. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {Get.snackbar(
        'Error',
        'An unexpected error occurred: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Share image using share_plus package
  Future<void> _shareImage() async {
    try {
      controller.isSharing.value = true;

      // Check if we have a valid image URL
      String imageUrl = controller.generatedImageUrl.value.isNotEmpty
          ? controller.generatedImageUrl.value
          : controller.openaiImageUrl.value;

      if (imageUrl.isEmpty) {
        Get.snackbar(
          'Error',
          'No image available to share',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Download the image
      final response = await http.get(
        Uri.parse(imageUrl),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      );

      if (response.statusCode == 200) {
        // Get temporary directory
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'glimmcatcher_ai_share_$timestamp.jpg';
        final filePath = '${tempDir.path}/$fileName';

        // Write image data to file
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        // Prepare share text
        String shareText = 'Check out this AI-generated image from GlimmCatcher!';
        if (controller.promptController.text.isNotEmpty) {
          shareText += '\n\nPrompt: "${controller.promptController.text}"';
        }

        // Share the image with text
        await Share.shareXFiles(
          [XFile(filePath)],
          text: shareText,
          subject: 'AI Generated Image - GlimmCatcher',
        );

        // Clean up temporary file after a delay
        Future.delayed(const Duration(seconds: 5), () async {
          try {
            if (await file.exists()) {
              await file.delete();
            }
          } catch (e) {
            print('Error deleting temporary file: $e');
          }
        });

        Get.snackbar(
          'Success',
          'Image shared successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        throw Exception('Failed to download image: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sharing image: $e');
      Get.snackbar(
        'Error',
        'Failed to share image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      controller.isSharing.value = false;
    }
  }
}