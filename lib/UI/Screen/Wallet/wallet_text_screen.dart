import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:glimmcatcher/UI/Screen/Wallet/models/wallet_data.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/service/wallet_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class WalletTextScreen extends StatefulWidget {
  final List<WalletData> walletData;
  final Function(String)? onItemDeleted;

  const WalletTextScreen({
    super.key,
    required this.walletData,
    this.onItemDeleted,
  });

  @override
  State<WalletTextScreen> createState() => _WalletTextScreenState();
}

class _WalletTextScreenState extends State<WalletTextScreen> {
  late List<WalletData> _localWalletData;
  late List<WalletData> _filteredWalletData;
  bool _isDeleting = false;

  // Search functionality
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _localWalletData = List.from(widget.walletData);
    _filteredWalletData = _localWalletData.where((item) => item.type == 'text').toList();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredWalletData = _localWalletData.where((item) => item.type == 'text').toList();
      } else {
        _filteredWalletData = _localWalletData
            .where((item) =>
        item.type == 'text' &&
            ((item.text?.title?.toLowerCase().contains(query) ?? false) ||
                (item.text?.description?.toLowerCase().contains(query) ?? false)))
            .toList();
      }
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _filteredWalletData = _localWalletData.where((item) => item.type == 'text').toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;

    if (_localWalletData.where((item) => item.type == 'text').isEmpty) {
      return Center(
        child: Text(
          'No text entries found',
          style: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
      );
    }

    return Stack(
      children: [
        Column(
          children: [
            // Search Box
            Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFDB92FE), Color(0xFFFBC774)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                margin: EdgeInsets.all(1),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _isSearching
                    ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search text entries...',
                    hintStyle: GoogleFonts.urbanist(
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.w400,
                    ),
                    prefixIcon: ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: AppColors.gradiantColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Icon(
                        Icons.search,
                        color: Colors.white,
                      ),
                    ),
                    suffixIcon: IconButton(
                      onPressed: _toggleSearch,
                      icon: Icon(
                        Icons.close,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                )
                    : GestureDetector(
                  onTap: _toggleSearch,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    child: Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(
                            colors: AppColors.gradiantColors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds),
                          child: Icon(
                            Icons.search,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 10),
                        GradientText(
                          'Search text entries...',
                          colors: AppColors.gradiantColors,
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Search Results Info
            if (_isSearching && _searchController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      'Found ${_filteredWalletData.length} result${_filteredWalletData.length != 1 ? 's' : ''}',
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

            // List View
            Expanded(
              child: _filteredWalletData.isEmpty && _searchController.text.isNotEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: AppColors.gradiantColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Icon(
                        Icons.search_off,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No results found',
                      style: GoogleFonts.urbanist(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Try searching with different keywords',
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 10),
                itemCount: _filteredWalletData.length,
                itemBuilder: (context, index) {
                  final item = _filteredWalletData[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: GestureDetector(
                      // Add long press for delete functionality
                      onLongPress: () => _showDeleteConfirmation(item, index),
                      child: Container(
                        height: 170,
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFDB92FE), Color(0xFFFBC774)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          margin: EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(height / 100),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      ShaderMask(
                                        shaderCallback: (bounds) => LinearGradient(
                                          colors: AppColors.gradiantColors,
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ).createShader(bounds),
                                        child: Icon(
                                          Icons.calendar_month,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      GradientText(
                                        _formatDate(item.createdAt),
                                        colors: AppColors.gradiantColors,
                                        style: GoogleFonts.urbanist(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      )
                                    ],
                                  ),
                                  SizedBox(height: height / 120),
                                  Text(
                                    _getDisplayTitle(item),
                                    style: GoogleFonts.urbanist(
                                      color: Color(0xFF585574),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18,
                                    ),
                                  ),
                                  SizedBox(height: height / 180),
                                  // Content with inline "More..." button
                                  RichText(
                                    text: TextSpan(
                                      text: _getDisplayContent(item),
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                        fontSize: 16,
                                      ),
                                      children: [
                                        if (_shouldShowMoreButton(item))
                                          TextSpan(
                                            text: ' read more',
                                            style: GoogleFonts.urbanist(
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xffFBE774),
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () {
                                                _showFullTextDialog(context, item);
                                              },
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        // Loading overlay when deleting
        if (_isDeleting)
          Container(
            color: Colors.black54,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }

  // Delete confirmation dialog
  void _showDeleteConfirmation(WalletData item, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete Text Entry',
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w800,
              color: Colors.red.shade700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to delete this text entry?',
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(
                'Title: ${_getDisplayTitle(item)}',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Date: ${_formatDate(item.createdAt)}',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'This action cannot be undone.',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w500,
                  color: Colors.red.shade600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              // Add instruction for user
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Colors.blue.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Tip: Long press on any text item to delete',
                        style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w400,
                          color: Colors.blue.shade700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.urbanist(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteTextItem(item, index);
              },
              child: Text(
                'Delete',
                style: GoogleFonts.urbanist(
                  color: Colors.red.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Delete text item
  Future<void> _deleteTextItem(WalletData item, int index) async {
    // Get the login token from TokenService
    final authToken = TokenService.getLoginToken();

    if (authToken == null || authToken.isEmpty) {
      _showError('Authentication token not available. Please log in again.');
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      // Call delete API with token from TokenService
      bool success = await WalletService.deleteWalletItem(
        token: authToken,
        itemId: item.id,
      );

      if (success) {
        setState(() {
          _localWalletData.removeWhere((data) => data.id == item.id);
          // Update filtered data as well
          _filteredWalletData.removeWhere((data) => data.id == item.id);
          _isDeleting = false;
        });

        _showSuccess('Text entry deleted successfully');

        // Call callback if provided
        widget.onItemDeleted?.call(item.id);
      } else {
        setState(() {
          _isDeleting = false;
        });
        _showError('Failed to delete text entry');
      }
    } catch (e) {
      setState(() {
        _isDeleting = false;
      });
      _showError('Error deleting text entry: ${e.toString()}');

      // Check if it's an authentication error
      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        _showError('Session expired. Please log in again.');
      }
    }
  }

  // Show success message
  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // Show error message
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonthName(date.month)} ${date.year}';
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  String _getDisplayTitle(WalletData item) {
    if (item.text?.title != null && item.text!.title.isNotEmpty) {
      String title = item.text!.title;
      return title.length > 30 ? '${title.substring(0, 30)}...' : title;
    }
    return 'Untitled Text';
  }

  String _getDisplayContent(WalletData item) {
    if (item.text?.description != null && item.text!.description.isNotEmpty) {
      String content = item.text!.description;
      // Remove the "..." from here since we'll add "More..." separately
      return content.length > 150 ? content.substring(0, 150) : content;
    }
    return 'No content available';
  }

  // Check if content needs truncation - More button will show only when needed
  bool _shouldShowMoreButton(WalletData item) {
    bool titleTruncated = false;
    bool contentTruncated = false;

    // Check if title is truncated
    if (item.text?.title != null && item.text!.title.isNotEmpty) {
      titleTruncated = item.text!.title.length > 30;
    }

    // Check if content is truncated
    if (item.text?.description != null && item.text!.description.isNotEmpty) {
      contentTruncated = item.text!.description.length > 150;
    }

    // Show "More..." only if either title or content is truncated
    return titleTruncated || contentTruncated;
  }

  void _showFullTextDialog(BuildContext context, WalletData item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Full Text',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Date: ${_formatDate(item.createdAt)}',
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 10),
                Text(
                  'Title:',
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 5),
                Text(
                  item.text?.title ?? 'No title available',
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 10),
                Text(
                  'Content:',
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 5),
                Text(
                  item.text?.description ?? 'No content available',
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w400),
                ),
                // Add tip about long press to delete
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.touch_app,
                        size: 16,
                        color: Colors.orange.shade600,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Long press on text item to delete',
                          style: GoogleFonts.urbanist(
                            fontWeight: FontWeight.w400,
                            color: Colors.orange.shade700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: GoogleFonts.urbanist(
                  color: AppColors.themeColor,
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