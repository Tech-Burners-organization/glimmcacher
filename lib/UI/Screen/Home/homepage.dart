import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Home/notification_screen.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:glimmcatcher/UI/Widgets/drawer.dart';
import 'package:glimmcatcher/UI/service/notification_service.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';
import 'package:glimmcatcher/core/routes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Use the singleton instance directly
  final NotificationService _notificationService = NotificationService();
  bool _isListening = false;

  final List<String> screenRoutes = [
    AppRoutes.GENERATE_AI,
    AppRoutes.VOICE_SCREEN,
    AppRoutes.IMAGE_VIDEO_SCREEN,
    AppRoutes.TEXT_SCREEN,
  ];

  final List<String> titles = [
    "Wallet make AI Generate",
    "Wallet as a voice",
    "Wallet as a image/video",
    "Wallet as a text"
  ];

  final List<String> backgroundImages = [
    AssetPath.aiGeneratePng,
    AssetPath.voice,
    AssetPath.imageVideo,
    AssetPath.text,
  ];

  @override
  void initState() {
    super.initState();
    _setupNotificationListener();
  }

  void _setupNotificationListener() {
    // Only add listener if not already listening
    if (!_isListening) {
      _notificationService.addListener(_onNotificationUpdate);
      _isListening = true;
      print('🎧 Homepage: Added notification listener');
    }

    // Initialize socket if needed and user is available
    final userId = UserService.getUserId();
    if (userId != null && userId.isNotEmpty) {
      if (!_notificationService.isInitialized) {
        print('🚀 Homepage: Initializing notification service for user: $userId');
        _notificationService.initSocket(
          userId,
          serverUrl: 'https://glimmcatcher-backend.onrender.com',
        );
      } else {
        print('✅ Homepage: Notification service already initialized');
      }
    }
  }

  void _onNotificationUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: MyDrawer(),
        body: Padding(
          padding: EdgeInsets.all(height / 50),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headerSection(context, height, width),
                SizedBox(height: height / 100),
                Text(
                  'What Memories Will You',
                  style: GoogleFonts.urbanist(
                    fontSize: height / 36,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xff585574),
                  ),
                ),
                GradientText(
                  'Capture Today?',
                  style: GoogleFonts.urbanist(
                    fontSize: height / 36,
                    color: Colors.pink,
                    fontWeight: FontWeight.w800,
                  ),
                  colors: AppColors.gradiantColors,
                ),
                SizedBox(height: height / 58),
                mainSection(height, width),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget mainSection(double height, double width) {
    return SizedBox(
      height: height / 1.6,
      child: GridView.builder(
        itemCount: titles.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          childAspectRatio: 0.7,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          crossAxisCount: 2,
        ),
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(backgroundImages[index]),
                fit: BoxFit.fill,
              ),
              borderRadius: BorderRadius.circular(10),
              color: const Color.fromARGB(255, 102, 49, 107),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  titles[index],
                  style: GoogleFonts.urbanist(
                    fontSize: height / 58,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: height / 72),
                GestureDetector(
                  onTap: () {
                    Get.toNamed(screenRoutes[index]);
                  },
                  child: Container(
                    width: 140,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppColors.gradiantColors,
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'Generate',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: height / 68,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height / 48),
              ],
            ),
          );
        },
      ),
    );
  }

  Row headerSection(BuildContext context, double height, double width) {
    String userName = UserService.getUserDisplayName();
    String userInitials = UserService.getUserInitials();
    String? userProfileImage = UserService.getUserProfileImage();
    bool hasUserData = UserService.hasUserData();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              child: CircleAvatar(
                radius: height / 34,
                backgroundColor: Colors.grey,
                child: hasUserData
                    ? CircleAvatar(
                  radius: height / 35,
                  backgroundColor: AppColors.gradiantColors[0],
                  child: userProfileImage != null && userProfileImage.isNotEmpty
                      ? ClipOval(
                    child: Image.network(
                      userProfileImage,
                      width: (height / 35) * 2,
                      height: (height / 35) * 2,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        print('Homepage: Error loading profile image: $error');
                        return Text(
                          userInitials,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: height / 42,
                            fontWeight: FontWeight.bold,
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
                            strokeWidth: 1.5,
                            color: Colors.white,
                          ),
                        );
                      },
                    ),
                  )
                      : Text(
                    userInitials,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: height / 42,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    : CircleAvatar(
                  radius: height / 35,
                  backgroundImage: AssetImage(AssetPath.onBoardingImage),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, $userName!',
                  style: TextStyle(
                    fontSize: height / 46,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                Text(
                  hasUserData ? 'How do you feel today?' : 'Welcome! Please login',
                  style: TextStyle(
                    fontSize: height / 58,
                    fontWeight: FontWeight.w300,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        // Enhanced notification button with badge
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationScreen(),
              ),
            );
          },
          child: Stack(
            children: [
              Container(
                height: height / 21,
                width: height / 21,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [
                      Color(0xffDB92FE),
                      Color(0xffFBC774),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Icon(
                  Icons.notification_important,
                  color: Colors.white,
                ),
              ),
              // Enhanced notification badge
              if (_notificationService.unreadCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: EdgeInsets.all(_notificationService.unreadCount > 9 ? 4 : 6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white,
                        width: 1,
                      ),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 8,
                      minHeight: 8,
                    ),
                    child: _notificationService.unreadCount <= 9
                        ? const SizedBox()
                        : Text(
                      _notificationService.unreadCount > 9
                          ? '9+'
                          : _notificationService.unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    // Only remove listener if we were listening
    if (_isListening) {
      _notificationService.removeListener(_onNotificationUpdate);
      _isListening = false;
      print('🎧 Homepage: Removed notification listener');
    }
    super.dispose();
  }
}