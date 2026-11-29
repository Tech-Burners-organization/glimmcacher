import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/change_password_screen.dart';
import 'package:glimmcatcher/UI/Screen/Home/about_us.dart';
import 'package:glimmcatcher/UI/Screen/Home/privacy_policy.dart';
import 'package:glimmcatcher/UI/Screen/Home/profile_update_screen.dart';
import 'package:glimmcatcher/UI/Screen/Home/terms_of_services.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Widgets/onBoarding.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';
import 'package:google_fonts/google_fonts.dart';


class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key,});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {

  String userName = '';
  String userEmail = '';
  String userInitials = '';
  String? userProfileImage;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    setState(() {
      userName = UserService.getUserDisplayName();
      userEmail = UserService.getUserEmail() ?? 'No email';
      userInitials = UserService.getUserInitials();
      userProfileImage = UserService.getUserProfileImage();

      // Debug print to check if image URL is loaded
      print('Drawer: Loading profile image: $userProfileImage');
    });
  }

  void refreshUserData() {
    _loadUserData();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return SizedBox(
      width: width / 1.5,
      child: Drawer(
        child: ListView(
          children: <Widget>[
            drawerHeader(context, height, width),
            Padding(
              padding: EdgeInsets.all(height / 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  costomRow(
                      context, Icons.edit, 'Edit Profile', Icons.chevron_right,
                          () async {
                        // Navigate to profile update and wait for result
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ProfileUpdateScreen()),
                        );

                        // If profile was updated, refresh the drawer data
                        if (result == true) {
                          _loadUserData();
                        }
                      }, height, width),
                  SizedBox(
                    height: height / 44,
                  ),
                  costomRow(context, Icons.lock_outline, 'Changed password',
                      Icons.chevron_right, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ChangePasswordScreen()),
                        );
                      }, height, width),
                  SizedBox(
                    height: height / 44,
                  ),
                  costomRow(
                      context, Icons.info_outline, 'About Us', Icons.chevron_right,
                          () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => AboutUs()));
                      }, height, width),
                  SizedBox(
                    height: height / 44,
                  ),
                  costomRow(context, Icons.gavel, 'Privacy Policy',
                      Icons.chevron_right, () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => PrivacyPolicy()));
                      }, height, width),
                  SizedBox(
                    height: height / 44,
                  ),
                  costomRow(context, Icons.description, 'Terms of Services',
                      Icons.chevron_right, () {
                        Get.to(() => const TermsOfServices());
                      }, height, width),
                  SizedBox(
                    height: height / 44,
                  ),
                  // Updated Sign Out Button
                  GestureDetector(
                    onTap: () => _handleSignOut(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: height / 30,
                              width: height / 30,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                size: height / 44,
                                Icons.logout_outlined,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(
                              width: width / 40,
                            ),
                            Text(
                              'Sign out',
                              style: GoogleFonts.urbanist(
                                  fontSize: height / 50,
                                  fontWeight: FontWeight.w500),
                            )
                          ],
                        ),
                        Icon(Icons.chevron_right)
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  DrawerHeader drawerHeader(BuildContext context, double height, double width) {
    return DrawerHeader(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.gradiantColors,
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: height / 60),
                child: Container(
                  width: (height / 24) * 2, // Slightly larger than before
                  height: (height / 24) * 2,
                  padding: const EdgeInsets.all(1), // Space for border
                  decoration: BoxDecoration(
                    color: Colors.grey, // Border color
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: (height / 24),
                    child: userProfileImage != null && userProfileImage!.isNotEmpty
                        ? ClipOval(
                      child: Image.network(
                        userProfileImage!,
                        width: (height / 24) * 2,
                        height: (height / 24) * 2,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print('Error loading profile image: $error');
                          return Text(
                            userInitials,
                            style: TextStyle(
                              fontSize: height / 40,
                              fontWeight: FontWeight.bold,
                              color: AppColors.gradiantColors[0],
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2,
                              color: AppColors.gradiantColors[0],
                            ),
                          );
                        },
                      ),
                    )
                        : Text(
                      userInitials,
                      style: TextStyle(
                        fontSize: height / 40,
                        fontWeight: FontWeight.bold,
                        color: AppColors.gradiantColors[0],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: height / 120),
              Text(
                userName,
                style: TextStyle(
                  fontSize: height / 50,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                userEmail,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w300,
                  fontSize: height / 68,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Row costomRow(BuildContext context, IconData circleIcon, String name,
      IconData icon, VoidCallback navigator, double height, double width) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: navigator,
          child: Row(
            children: [
              Container(
                height: height / 30,
                width: height / 30,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppColors.gradiantColors),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  size: height / 44,
                  circleIcon,
                  color: Colors.white,
                ),
              ),
              SizedBox(
                width: width / 40,
              ),
              Text(
                name,
                style: GoogleFonts.urbanist(
                    fontSize: height / 50, fontWeight: FontWeight.w500),
              )
            ],
          ),
        ),
        Icon(icon)
      ],
    );
  }

  // Updated sign out functionality with UserService logout
  void _handleSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Sign Out',
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to sign out, $userName?',
            style: GoogleFonts.urbanist(),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.urbanist(
                  color: Colors.grey[600],
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                // Perform complete logout using UserService
                UserService.logout();

                Get.snackbar(
                  'Success',
                  'You have been signed out successfully',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),
                );

                Navigator.of(context).pop();

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OnboardingView(),
                  ),
                      (route) => false,
                );

                // Alternative using GetX navigation (if you're using GetX routing):
                // Get.offAllNamed('/login'); // Replace with your login route
              },
              child: Text(
                'Sign Out',
                style: GoogleFonts.urbanist(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}