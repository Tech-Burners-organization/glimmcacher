import 'package:flutter/material.dart';
import 'package:glimmcatcher/UI/Screen/Wallet/models/wallet_data.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:glimmcatcher/UI/service/wallet_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'package:gal/gal.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;

class ImageGenerateScreen extends StatefulWidget {
  final List<WalletData> walletData;
  final Function(String)? onItemDeleted;

  const ImageGenerateScreen({
    super.key,
    required this.walletData,
    this.onItemDeleted,
  });

  @override
  State<ImageGenerateScreen> createState() => _ImageGenerateScreenState();
}

class _ImageGenerateScreenState extends State<ImageGenerateScreen> {
  late List<WalletData> _localWalletData;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    // Filter only ai_generate type data
    _localWalletData = widget.walletData
        .where((item) => item.type == 'ai_generate')
        .toList();

    // Debug: Print the filtered data to check what we have
    print('🎯 AI Generate Items Found: ${_localWalletData.length}');
    for (var item in _localWalletData) {
      print('📦 Item ID: ${item.id}');
      print('🎨 Image Video Data: ${item.imageVideo}');
      final url = _getAIImageUrl(item);
      print('🖼️ Extracted URL: $url');
      print('---');
    }
  }

  @override
  void didUpdateWidget(ImageGenerateScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.walletData != oldWidget.walletData) {
      setState(() {
        _localWalletData = widget.walletData
            .where((item) => item.type == 'ai_generate')
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;

    if (_localWalletData.isEmpty) {
      return _buildEmptyState();
    }

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: GridView.builder(
            itemCount: _localWalletData.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              childAspectRatio: 0.9,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              crossAxisCount: 2,
            ),
            itemBuilder: (context, index) {
              final item = _localWalletData[index];
              return _buildAIGeneratedItem(item, index, height);
            },
          ),
        ),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No AI generated images found',
            style: GoogleFonts.urbanist(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your AI-generated images will appear here',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAIGeneratedItem(WalletData item, int index, double height) {
    final imageUrl = _getAIImageUrl(item);

    // Debug print for each item
    print('🎨 Building item ${item.id} with URL: $imageUrl');

    return GestureDetector(
      onTap: () => _showFullScreenImage(context, item),
      onLongPress: () => _showDeleteConfirmation(item, index),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color.fromARGB(255, 102, 49, 107),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                placeholder: (context, url) => Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(AssetPath.women),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
                errorWidget: (context, url, error) {
                  print('❌ Image load error for $url: $error');
                  return Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(AssetPath.women),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.error_outline,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  );
                },
              )
                  : Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AssetPath.women),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white70,
                        size: 32,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'No Image URL',
                        style: GoogleFonts.urbanist(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Date overlay
          Positioned(
            left: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _formatDate(item.createdAt),
                style: GoogleFonts.urbanist(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          // AI indicator
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade600, Colors.pink.shade600],
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 12,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    'AI',
                    style: GoogleFonts.urbanist(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Action buttons
          Positioned(
            left: 10,
            bottom: 10,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _downloadAIImage(context, item),
                  child: Container(
                    height: height / 28,
                    width: height / 28,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: AppColors.gradiantColors,
                      ),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Icon(
                      Icons.download,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Simplified AI image URL extraction using the structured model
  String? _getAIImageUrl(WalletData item) {
    print('🔍 Extracting URL from item: ${item.id}');
    print('📦 ImageVideo data: ${item.imageVideo}');
    print('🎨 AI Generate data: ${item.imageVideo?.aiGenerate}');

    // Use the structured model's helper method
    final url = item.aiImageUrl;
    print('🖼️ Extracted URL: $url');

    return url;
  }

  // Show full screen image viewer
  void _showFullScreenImage(BuildContext context, WalletData item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullScreenImageViewer(
          item: item,
          onDownload: () => _downloadAIImage(context, item),
          onDelete: () {
            final index = _localWalletData.indexWhere((data) => data.id == item.id);
            if (index != -1) {
              Navigator.pop(context); // Close the full screen viewer
              _showDeleteConfirmation(item, index);
            }
          },
        ),
      ),
    );
  }

  // Delete confirmation dialog
  void _showDeleteConfirmation(WalletData item, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete AI Generated Image',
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
                'Are you sure you want to delete this AI generated image?',
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(
                'Date: ${_formatDate(item.createdAt)}',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.purple.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: Colors.purple.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Tip: Long press on any AI image to delete',
                        style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w400,
                          color: Colors.purple.shade700,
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
                _deleteAIImageItem(item, index);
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

  // Delete AI generated image item
  Future<void> _deleteAIImageItem(WalletData item, int index) async {
    final authToken = TokenService.getLoginToken();

    if (authToken == null || authToken.isEmpty) {
      _showError('Authentication token not available. Please log in again.');
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      bool success = await WalletService.deleteWalletItemWithVerification(
        token: authToken,
        itemId: item.id,
      );

      if (success) {
        setState(() {
          _localWalletData.removeWhere((data) => data.id == item.id);
          _isDeleting = false;
        });

        _showSuccess('AI generated image deleted successfully');
        widget.onItemDeleted?.call(item.id);
      } else {
        setState(() {
          _isDeleting = false;
        });
        _showError('Failed to delete AI generated image');
      }
    } catch (e) {
      setState(() {
        _isDeleting = false;
      });

      String errorMessage = 'Error deleting AI image: ${e.toString()}';

      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        errorMessage = 'Session expired. Please log in again.';
      }

      _showError(errorMessage);
    }
  }

  Future<void> _downloadAIImage(BuildContext context, WalletData item) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Saving AI generated image...',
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

      if (!await Gal.hasAccess()) {
        await Gal.requestAccess();
      }

      final imageUrl = _getAIImageUrl(item);

      if (imageUrl != null && imageUrl.isNotEmpty) {
        // Download AI generated image from network
        final response = await http.get(Uri.parse(imageUrl));
        if (response.statusCode == 200) {
          final bytes = response.bodyBytes;

          await Gal.putImageBytes(
            bytes,
            name: "glimm_ai_image_${item.createdAt.millisecondsSinceEpoch}",
          );
        } else {
          throw Exception('Failed to download AI generated image');
        }
      } else {
        // Fallback to asset image
        final ByteData data = await rootBundle.load(AssetPath.women);
        final Uint8List bytes = data.buffer.asUint8List();

        await Gal.putImageBytes(
          bytes,
          name: "glimm_ai_image_${item.createdAt.millisecondsSinceEpoch}",
        );
      }

      Navigator.of(context).pop();
      _showSnackBar(context, 'AI generated image saved to gallery successfully!', Colors.green);

    } catch (e) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      String errorMessage = 'Failed to save AI generated image';
      if (e.toString().contains('permission')) {
        errorMessage = 'Permission denied. Please allow access to photos.';
      } else if (e.toString().contains('space')) {
        errorMessage = 'Not enough storage space';
      }

      _showSnackBar(context, errorMessage, Colors.red);
      print('Download error: $e');
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: GoogleFonts.urbanist(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: GoogleFonts.urbanist(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.urbanist(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

// Full Screen Image Viewer Widget
class FullScreenImageViewer extends StatelessWidget {
  final WalletData item;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const FullScreenImageViewer({
    super.key,
    required this.item,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = _getAIImageUrl(item);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'AI Generated Image',
          style: GoogleFonts.urbanist(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: onDownload,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: onDelete,
          ),
        ],
      ),
      body: Center(
        child: Hero(
          tag: 'ai_image_${item.id}',
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 3.0,
            child: imageUrl != null && imageUrl.isNotEmpty
                ? CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              placeholder: (context, url) => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              errorWidget: (context, url, error) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.white,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load image',
                      style: GoogleFonts.urbanist(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
                : Image.asset(
              AssetPath.women,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.7),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.purple.shade600, Colors.pink.shade600],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'AI Generated',
                          style: GoogleFonts.urbanist(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(item.createdAt),
                    style: GoogleFonts.urbanist(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Simplified AI image URL extraction (same as main class)
  String? _getAIImageUrl(WalletData item) {
    return item.aiImageUrl;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}