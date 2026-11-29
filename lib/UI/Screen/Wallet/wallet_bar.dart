import 'package:flutter/material.dart';
import 'package:glimmcatcher/UI/Screen/Wallet/image_generate.dart';
import 'package:glimmcatcher/UI/Screen/Wallet/models/wallet_data.dart';
import 'package:glimmcatcher/UI/Screen/Wallet/wallet_image_video_screen.dart';
import 'package:glimmcatcher/UI/Screen/Wallet/wallet_text_screen.dart';
import 'package:glimmcatcher/UI/Screen/Wallet/wallet_voice_section.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:glimmcatcher/UI/service/wallet_service.dart';
import 'package:google_fonts/google_fonts.dart';


class WalletBarScreenState extends StatefulWidget {
  const WalletBarScreenState({super.key});

  @override
  State<WalletBarScreenState> createState() => _WalletBarScreenStateState();
}

class _WalletBarScreenStateState extends State<WalletBarScreenState> {
  int selectedPage = 0;
  List<WalletData> walletData = [];
  bool isLoading = false;
  String? errorMessage;

  // Type mappings
  final Map<int, String> pageTypeMap = {
    0: 'text',
    1: 'voice',
    2: 'image_video',
    3: 'ai_generate',
  };

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  Future<void> _loadWalletData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      String? authToken = TokenService.getLoginToken();

      if (authToken == null) {
        setState(() {
          errorMessage = 'No authentication token found. Please login again.';
          isLoading = false;
        });
        return;
      }

      String? filterType = pageTypeMap[selectedPage];
      final response = await WalletService.getWalletData(
        token: authToken,
        type: filterType,
      );

      setState(() {
        walletData = response.data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  void _onTabChanged(int index) {
    setState(() {
      selectedPage = index;
    });
    _loadWalletData();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            'Wallet',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: EdgeInsets.all(height / 72),
          child: Column(
            children: [
              // Tab Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTabButton('Text', 0),
                  _buildTabButton('Voice', 1),
                  _buildTabButton('Image/Video', 2),
                  _buildTabButton('AI Generate', 3),
                ],
              ),
              SizedBox(height: height / 36),

              // Content Area
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    double height = MediaQuery.of(context).size.height;
    bool isSelected = selectedPage == index;

    return GestureDetector(
      onTap: () => _onTabChanged(index),
      child: Text(
        title,
        style: TextStyle(
          decorationColor: AppColors.themeColor,
          decoration: isSelected ? TextDecoration.underline : TextDecoration.none,
          fontSize: height / 50,
          fontWeight: FontWeight.w400,
          color: isSelected ? AppColors.themeColor : Colors.black,
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.themeColor),
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Error loading data',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: GoogleFonts.urbanist(color: Colors.grey),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Check if user needs to login again
                if (errorMessage?.contains('authentication') == true) {
                  // Navigate to login screen
                  // Navigator.pushReplacementNamed(context, '/login');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please login again')),
                  );
                } else {
                  _loadWalletData();
                }
              },
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (walletData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No data found',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'No items in this category yet',
              style: GoogleFonts.urbanist(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Filter data based on selected page
    List<WalletData> filteredData = walletData.where((item) {
      return item.type == pageTypeMap[selectedPage];
    }).toList();

    if (filteredData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No ${pageTypeMap[selectedPage]} data found',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    // Return appropriate screen based on selected page
    switch (selectedPage) {
      case 0:
        return WalletTextScreen(walletData: filteredData);
      case 1:
        return WalletVoiceScreen(walletData: filteredData);
      case 2:
        return WalletImageVideoScreen(walletData: filteredData);
      case 3:
        return ImageGenerateScreen(walletData: filteredData);
      default:
        return WalletTextScreen(walletData: filteredData);
    }
  }
}
