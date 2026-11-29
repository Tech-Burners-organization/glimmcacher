import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Widgets/onBoarding.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:glimmcatcher/UI/Screen/Home/main_bottom_navbar_screen.dart';
import 'package:glimmcatcher/UI/Screen/Auth/auth_screen.dart';
import 'package:glimmcatcher/core/routes.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkUserSession();
  }

  void _checkUserSession() async {
    // Add a small delay for splash screen visibility
    await Future.delayed(const Duration(seconds: 2));

    // Check user session
    bool isLoggedIn = TokenService.isLoggedIn();
    bool hasUserData = UserService.hasUserData();

    print('Session check in splash - isLoggedIn: $isLoggedIn, hasUserData: $hasUserData');

    if (isLoggedIn && hasUserData) {
      print('User has valid session, redirecting to home');
      Get.offAll(() => const MainButtonNavbarScreen());
    } else if (TokenService.hasSignupToken()) {
      print('User has signup token but not logged in, redirecting to auth');
      Get.offAll(() => const AuthScreen());
    } else {
      print('New user or logged out, showing get started button');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToOnboarding() {
    Get.offAll(() => const OnboardingView());
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AssetPath.splashScreenLogo,
                  width: width / 1.4,
                ),
                SizedBox(height: height / 20),
                Text(
                  'Find your missing',
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.w600,
                    fontSize: height / 32,
                    color: const Color(0xFF585574),
                  ),
                ),
                Text(
                  'puzzle piece 💝😍',
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.w900,
                    fontSize: height / 36,
                    color: const Color(0xFFDB92FE),
                  ),
                ),
                SizedBox(
                  width: width / 1.1,
                  child: Text(
                    'Find your missing one and share your passions, quirks, and everything in between. Your exciting adventure starts here! 😉',
                    style: GoogleFonts.urbanist(
                      fontSize: height / 52,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: height / 36),

                // Show loading indicator while checking session or Get Started button
                _isLoading
                    ? CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    const Color(0xFFDB92FE),
                  ),
                )
                    : SizedBox(
                  width: width / 2,
                  child: ElevatedButton(
                    onPressed: _navigateToOnboarding,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDB92FE),
                      foregroundColor: Colors.white,
                      fixedSize: const Size.fromWidth(double.maxFinite),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      shadowColor: const Color.fromARGB(255, 146, 75, 179),
                      elevation: 5,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 0),
                      child: Text(
                        "Get Started",
                        style: TextStyle(
                          fontSize: height / 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}