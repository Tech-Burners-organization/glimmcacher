import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/core/routes.dart';

class OnboardingPage extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  final List<String> highlightedText;
  final String backgroundImage;

  const OnboardingPage({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.highlightedText,
    required this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Background Image from API
        SizedBox(
          height: height / 1.45,
          width: MediaQuery.of(context).size.width,
          child: Image.network(
            backgroundImage,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[800],
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, size: 80, color: Colors.white),
                      SizedBox(height: 10),
                      Text(
                        'Image not available',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: Colors.grey[900],
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                        : null,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
        ),

        // Content Card
        Positioned(
          bottom: height / 4.5,
          left: width / 10,
          right: width / 15,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: height / 4,
                decoration: BoxDecoration(
                  color: Color.fromARGB(189, 127, 127, 124),
                  borderRadius: BorderRadiusDirectional.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(height / 65),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontSize: height / 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          subtitle,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontSize: height / 46,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Decorative Circle Images
              Positioned(
                top: -(height / 24),
                right: width / 8,
                child: Container(
                  height: height / 15,
                  width: width / 7,
                  decoration: BoxDecoration(
                    border: Border.all(width: 3, color: Colors.white),
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.grey,
                  ),
                  child: ClipOval(
                    child: Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: Colors.grey);
                      },
                    ),
                  ),
                ),
              ),
              Positioned(
                top: height / 24,
                right: 0,
                child: Container(
                  height: height / 22,
                  width: width / 10,
                  decoration: BoxDecoration(
                    border: Border.all(width: 3, color: Colors.white),
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.grey,
                  ),
                  child: ClipOval(
                    child: Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: Colors.grey);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Skip Button
        Positioned(
          top: height / 20,
          right: width / 20,
          child: GestureDetector(
            onTap: () {
              Get.toNamed(AppRoutes.AUTHPAGE);
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.transparent,
                border: Border.all(width: 1, color: Colors.white),
              ),
              height: height / 22,
              width: width / 5,
              child: Center(
                child: Text(
                  'Skip',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: height / 50,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}