import 'package:flutter/material.dart';
import 'package:glimmcatcher/UI/Screen/Home/controller/terms_of_services_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:flutter_html/flutter_html.dart';


class TermsOfServices extends StatelessWidget {
  const TermsOfServices({super.key});

  @override
  Widget build(BuildContext context) {
    final TermsOfServicesController controller = Get.put(TermsOfServicesController());
    double height = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Terms of Services',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return RefreshIndicator(
              onRefresh: controller.onRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: height * 0.8,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red[300],
                        ),
                        SizedBox(height: height * 0.02),
                        Text(
                          'Error Loading Terms',
                          style: GoogleFonts.urbanist(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: height * 0.01),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: height / 36),
                          child: Text(
                            controller.errorMessage.value,
                            style: GoogleFonts.urbanist(),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                        ElevatedButton(
                          onPressed: controller.retry,
                          child: Text(
                            'Retry',
                            style: GoogleFonts.urbanist(),
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                        Text(
                          'Pull down to refresh',
                          style: GoogleFonts.urbanist(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          // Check if terms content is empty or null
          if (controller.termsContent.value.isEmpty) {
            return RefreshIndicator(
              onRefresh: controller.onRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: height * 0.8,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: height * 0.02),
                        Text(
                          'No Terms Available',
                          style: GoogleFonts.urbanist(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: height * 0.01),
                        Text(
                          'Terms and conditions are not available at the moment.',
                          style: GoogleFonts.urbanist(
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: height * 0.02),
                        ElevatedButton(
                          onPressed: controller.retry,
                          child: Text(
                            'Refresh',
                            style: GoogleFonts.urbanist(),
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                        Text(
                          'Pull down to refresh',
                          style: GoogleFonts.urbanist(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.all(height / 72),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Using Html widget to render HTML content
                    Html(
                      data: controller.termsContent.value,
                      style: {
                        "body": Style(
                          fontFamily: GoogleFonts.urbanist().fontFamily,
                          textAlign: TextAlign.justify,
                        ),
                        "p": Style(
                          margin: Margins.symmetric(vertical: 8),
                        ),
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}