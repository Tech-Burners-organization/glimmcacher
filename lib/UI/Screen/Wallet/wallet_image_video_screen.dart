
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
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class WalletImageVideoScreen extends StatefulWidget {
  final List<WalletData> walletData;
  final Function(String)? onItemDeleted;

  const WalletImageVideoScreen({
    super.key,
    required this.walletData,
    this.onItemDeleted,
  });

  @override
  State<WalletImageVideoScreen> createState() => _WalletImageVideoScreenState();
}

class _WalletImageVideoScreenState extends State<WalletImageVideoScreen> {
  late List<WalletData> _localWalletData;
  bool _isDeleting = false;
  Map<String, String?> _videoThumbnails = {}; // Cache for video thumbnails

  @override
  void initState() {
    super.initState();
    // Filter only image_video type data
    _localWalletData = widget.walletData
        .where((item) => item.type == 'image_video')
        .toList();

    // Debug: Print the filtered data to check what we have
    print('🎯 Image/Video Items Found: ${_localWalletData.length}');
    for (var item in _localWalletData) {
      print('📦 Item ID: ${item.id}');
      print('🎨 Image Video Data: ${item.imageVideo}');
      final url = _getImageUrl(item);
      print('🖼️ Extracted URL: $url');
      print('📹 Is Video: ${_isVideo(item)}');
      print('---');
    }
  }

  @override
  void didUpdateWidget(WalletImageVideoScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.walletData != oldWidget.walletData) {
      setState(() {
        _localWalletData = widget.walletData
            .where((item) => item.type == 'image_video')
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
              return _buildImageVideoItem(item, index, height);
            },
          ),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No images or videos found',
            style: GoogleFonts.urbanist(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your uploaded images and videos will appear here',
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

  Widget _buildImageVideoItem(WalletData item, int index, double height) {
    final mediaUrl = _getImageUrl(item);
    final isVideo = _isVideo(item);

    // Debug print for each item
    print('🎨 Building item ${item.id} with URL: $mediaUrl, isVideo: $isVideo');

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
              child: mediaUrl != null && mediaUrl.isNotEmpty
                  ? _buildMediaPreview(mediaUrl, isVideo, item.id)
                  : _buildPlaceholder(),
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
          // Type indicator for image/video
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: isVideo ? Colors.red.shade600 : Colors.blue.shade600,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isVideo ? Icons.videocam : Icons.image,
                    color: Colors.white,
                    size: 12,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    isVideo ? 'VID' : 'IMG',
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
          // Play button overlay for videos
          if (isVideo)
            Positioned.fill(
              child: Center(
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 30,
                  ),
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
                  onTap: () => _downloadMedia(context, item),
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

  Widget _buildMediaPreview(String mediaUrl, bool isVideo, String itemId) {
    if (isVideo) {
      return _buildVideoThumbnail(mediaUrl, itemId);
    } else {
      return CachedNetworkImage(
        imageUrl: mediaUrl,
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
      );
    }
  }

  Widget _buildVideoThumbnail(String videoUrl, String itemId) {
    // Check if we have a cached thumbnail
    if (_videoThumbnails.containsKey(itemId)) {
      final thumbnailPath = _videoThumbnails[itemId];
      if (thumbnailPath != null && thumbnailPath.isNotEmpty) {
        return Image.file(
          File(thumbnailPath),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return _buildVideoPlaceholder();
          },
        );
      }
    }

    // Generate thumbnail if not cached
    return FutureBuilder<String?>(
      future: _generateVideoThumbnail(videoUrl, itemId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AssetPath.women),
                fit: BoxFit.cover,
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return Image.file(
            File(snapshot.data!),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) {
              return _buildVideoPlaceholder();
            },
          );
        }

        return _buildVideoPlaceholder();
      },
    );
  }

  Widget _buildVideoPlaceholder() {
    return Container(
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
              Icons.videocam,
              color: Colors.white70,
              size: 32,
            ),
            SizedBox(height: 8),
            Text(
              'Video',
              style: GoogleFonts.urbanist(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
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
              'No Media URL',
              style: GoogleFonts.urbanist(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _generateVideoThumbnail(String videoUrl, String itemId) async {
    try {
      // Check if already cached
      if (_videoThumbnails.containsKey(itemId)) {
        return _videoThumbnails[itemId];
      }

      final thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoUrl,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 200,
        quality: 75,
      );

      // Cache the thumbnail path
      if (thumbnailPath != null) {
        setState(() {
          _videoThumbnails[itemId] = thumbnailPath;
        });
      }

      return thumbnailPath;
    } catch (e) {
      print('❌ Video thumbnail generation error: $e');
      return null;
    }
  }

  String? _getImageUrl(WalletData item) {
    print('🔍 Extracting URL from item: ${item.id}');
    print('📦 ImageVideo data: ${item.imageVideo}');

    if (item.imageVideo != null) {
      final imageVideoData = item.imageVideo!;

      // Check if there's a direct URL in the imageVideo data
      if (imageVideoData.otherData != null) {
        final otherData = imageVideoData.otherData!;

        // Look for common URL patterns in the data
        if (otherData['url'] != null && otherData['url'].toString().isNotEmpty) {
          final url = otherData['url'].toString();
          print('🖼️ Found direct URL: $url');
          return url;
        }

        // Check for images array
        if (otherData['images'] != null && otherData['images'] is List) {
          final images = otherData['images'] as List;
          if (images.isNotEmpty) {
            if (images.first is Map && images.first['url'] != null) {
              final url = images.first['url'].toString();
              print('🖼️ Found images array URL: $url');
              return url;
            } else if (images.first is String) {
              final url = images.first.toString();
              print('🖼️ Found images string URL: $url');
              return url;
            }
          }
        }

        // Check for videos array
        if (otherData['videos'] != null && otherData['videos'] is List) {
          final videos = otherData['videos'] as List;
          if (videos.isNotEmpty) {
            if (videos.first is Map && videos.first['url'] != null) {
              final url = videos.first['url'].toString();
              print('🖼️ Found videos array URL: $url');
              return url;
            } else if (videos.first is String) {
              final url = videos.first.toString();
              print('🖼️ Found videos string URL: $url');
              return url;
            }
          }
        }

        // Check for any field that might contain a URL
        for (String key in otherData.keys) {
          final value = otherData[key];
          if (value is String && value.isNotEmpty &&
              (value.startsWith('http://') || value.startsWith('https://'))) {
            print('🖼️ Found URL in field $key: $value');
            return value;
          }
        }
      }

      // Check if there's an AI generate URL (fallback)
      if (imageVideoData.aiGenerate?.url != null &&
          imageVideoData.aiGenerate!.url.isNotEmpty) {
        final url = imageVideoData.aiGenerate!.url;
        print('🖼️ Found AI generate URL: $url');
        return url;
      }
    }

    print('❌ No URL found in imageVideo data');
    return null;
  }

  bool _isVideo(WalletData item) {
    if (item.imageVideo?.otherData != null) {
      final otherData = item.imageVideo!.otherData!;

      // Check if there are videos in the data
      if (otherData['videos'] != null && otherData['videos'] is List) {
        final videos = otherData['videos'] as List;
        return videos.isNotEmpty;
      }

      // Check for video indicators in URL or metadata
      final url = _getImageUrl(item);
      if (url != null) {
        return url.contains('.mp4') || url.contains('.mov') ||
            url.contains('.avi') || url.contains('.webm') ||
            url.contains('.mkv') || url.contains('video');
      }
    }
    return false;
  }

  // Show full screen image/video viewer
  void _showFullScreenImage(BuildContext context, WalletData item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullScreenMediaViewer(
          item: item,
          onDownload: () => _downloadMedia(context, item),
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
            'Delete ${_isVideo(item) ? 'Video' : 'Image'}',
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
                'Are you sure you want to delete this ${_isVideo(item) ? 'video' : 'image'}?',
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
                        'Tip: Long press on any ${_isVideo(item) ? 'video' : 'image'} to delete',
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
                _deleteImageItem(item, index);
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

  // Delete image/video item
  Future<void> _deleteImageItem(WalletData item, int index) async {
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
          // Also remove from thumbnail cache
          _videoThumbnails.remove(item.id);
          _isDeleting = false;
        });

        _showSuccess('${_isVideo(item) ? 'Video' : 'Image'} deleted successfully');
        widget.onItemDeleted?.call(item.id);
      } else {
        setState(() {
          _isDeleting = false;
        });
        _showError('Failed to delete ${_isVideo(item) ? 'video' : 'image'}');
      }
    } catch (e) {
      setState(() {
        _isDeleting = false;
      });

      String errorMessage = 'Error deleting ${_isVideo(item) ? 'video' : 'image'}: ${e.toString()}';

      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        errorMessage = 'Session expired. Please log in again.';
      }

      _showError(errorMessage);
    }
  }

  Future<void> _downloadMedia(BuildContext context, WalletData item) async {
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
                  'Saving ${_isVideo(item) ? 'video' : 'image'}...',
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

      final mediaUrl = _getImageUrl(item);

      if (mediaUrl != null && mediaUrl.isNotEmpty) {
        // Download from network
        final response = await http.get(Uri.parse(mediaUrl));
        if (response.statusCode == 200) {
          final bytes = response.bodyBytes;

          if (_isVideo(item)) {
            // For videos, use putVideo method if available, otherwise putImageBytes
            await Gal.putImageBytes(
              bytes,
              name: "glimm_video_${item.createdAt.millisecondsSinceEpoch}",
            );
          } else {
            // For images
            await Gal.putImageBytes(
              bytes,
              name: "glimm_image_${item.createdAt.millisecondsSinceEpoch}",
            );
          }
        } else {
          throw Exception('Failed to download media');
        }
      } else {
        // Fallback to asset image
        final ByteData data = await rootBundle.load(AssetPath.women);
        final Uint8List bytes = data.buffer.asUint8List();

        await Gal.putImageBytes(
          bytes,
          name: "glimm_image_${item.createdAt.millisecondsSinceEpoch}",
        );
      }

      Navigator.of(context).pop();
      _showSnackBar(context, '${_isVideo(item) ? 'Video' : 'Image'} saved to gallery successfully!', Colors.green);

    } catch (e) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      String errorMessage = 'Failed to save ${_isVideo(item) ? 'video' : 'image'}';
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

// Full Screen Media Viewer Widget
class FullScreenMediaViewer extends StatefulWidget {
  final WalletData item;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const FullScreenMediaViewer({
    super.key,
    required this.item,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  State<FullScreenMediaViewer> createState() => _FullScreenMediaViewerState();
}

class _FullScreenMediaViewerState extends State<FullScreenMediaViewer> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isPlaying = false;
  bool _showControls = true;
  String? _mediaUrl;
  bool _isVideo = false;

  @override
  void initState() {
    super.initState();
    _mediaUrl = _getImageUrl(widget.item);
    _isVideo = _isVideoFile(widget.item);

    if (_isVideo && _mediaUrl != null) {
      _initializeVideoPlayer();
    }

    // Hide controls after 3 seconds for videos
    if (_isVideo) {
      _startControlsTimer();
    }
  }

  void _initializeVideoPlayer() async {
    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(_mediaUrl!));
      await _videoController!.initialize();

      setState(() {
        _isVideoInitialized = true;
      });

      // Listen to video state changes
      _videoController!.addListener(() {
        if (mounted) {
          setState(() {
            _isPlaying = _videoController!.value.isPlaying;
          });
        }
      });

    } catch (e) {
      print('Video initialization error: $e');
      setState(() {
        _isVideoInitialized = false;
      });
    }
  }

  void _startControlsTimer() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });

    if (_showControls && _isPlaying) {
      _startControlsTimer();
    }
  }

  void _togglePlayPause() {
    if (_videoController != null && _isVideoInitialized) {
      setState(() {
        if (_videoController!.value.isPlaying) {
          _videoController!.pause();
          _showControls = true;
        } else {
          _videoController!.play();
          _startControlsTimer();
        }
      });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _showControls ? AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isVideo ? 'Video' : 'Image',
          style: GoogleFonts.urbanist(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: widget.onDownload,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: widget.onDelete,
          ),
        ],
      ) : null,
      body: GestureDetector(
        onTap: _isVideo ? _toggleControls : null,
        child: Center(
          child: Hero(
            tag: 'media_${widget.item.id}',
            child: _buildMediaContent(),
          ),
        ),
      ),
      bottomNavigationBar: _showControls ? _buildBottomBar() : null,
    );
  }

  Widget _buildMediaContent() {
    if (_isVideo) {
      return _buildVideoPlayer();
    } else {
      return _buildImageViewer();
    }
  }

  Widget _buildVideoPlayer() {
    if (_mediaUrl == null || _mediaUrl!.isEmpty) {
      return _buildErrorWidget('No video URL available');
    }

    if (!_isVideoInitialized) {
      if (_videoController == null) {
        return _buildErrorWidget('Failed to load video');
      }
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
        // Play/Pause button overlay
        if (_showControls)
          Container(
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(50),
            ),
            child: IconButton(
              icon: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 50,
              ),
              onPressed: _togglePlayPause,
            ),
          ),
        // Video progress bar
        if (_showControls)
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: _buildVideoProgressBar(),
          ),
      ],
    );
  }

  Widget _buildVideoProgressBar() {
    if (_videoController == null || !_isVideoInitialized) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(
            _formatDuration(_videoController!.value.position),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: VideoProgressIndicator(
              _videoController!,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: Colors.white,
                bufferedColor: Colors.white30,
                backgroundColor: Colors.white12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(_videoController!.value.duration),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildImageViewer() {
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 3.0,
      child: _mediaUrl != null && _mediaUrl!.isNotEmpty
          ? CachedNetworkImage(
        imageUrl: _mediaUrl!,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
        errorWidget: (context, url, error) => _buildErrorWidget('Failed to load image'),
      )
          : Image.asset(
        AssetPath.women,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _isVideo ? Icons.videocam_off : Icons.broken_image,
            color: Colors.white,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.urbanist(
              color: Colors.white,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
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
                    color: _isVideo ? Colors.red.shade600 : Colors.blue.shade600,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isVideo ? Icons.videocam : Icons.image,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isVideo ? 'Video' : 'Image',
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
                  _formatDate(widget.item.createdAt),
                  style: GoogleFonts.urbanist(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            // Video controls row
            if (_isVideo && _isVideoInitialized) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.replay_10,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      final currentPosition = _videoController!.value.position;
                      final newPosition = currentPosition - const Duration(seconds: 10);
                      _videoController!.seekTo(
                        newPosition < Duration.zero ? Duration.zero : newPosition,
                      );
                    },
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: IconButton(
                      icon: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 32,
                      ),
                      onPressed: _togglePlayPause,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.forward_10,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      final currentPosition = _videoController!.value.position;
                      final newPosition = currentPosition + const Duration(seconds: 10);
                      final duration = _videoController!.value.duration;
                      _videoController!.seekTo(
                        newPosition > duration ? duration : newPosition,
                      );
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Same URL extraction logic as main class
  String? _getImageUrl(WalletData item) {
    if (item.imageVideo?.otherData != null) {
      final otherData = item.imageVideo!.otherData!;

      if (otherData['url'] != null && otherData['url'].toString().isNotEmpty) {
        return otherData['url'].toString();
      }

      if (otherData['images'] != null && otherData['images'] is List) {
        final images = otherData['images'] as List;
        if (images.isNotEmpty) {
          if (images.first is Map && images.first['url'] != null) {
            return images.first['url'].toString();
          } else if (images.first is String) {
            return images.first.toString();
          }
        }
      }

      if (otherData['videos'] != null && otherData['videos'] is List) {
        final videos = otherData['videos'] as List;
        if (videos.isNotEmpty) {
          if (videos.first is Map && videos.first['url'] != null) {
            return videos.first['url'].toString();
          } else if (videos.first is String) {
            return videos.first.toString();
          }
        }
      }

      for (String key in otherData.keys) {
        final value = otherData[key];
        if (value is String && value.isNotEmpty &&
            (value.startsWith('http://') || value.startsWith('https://'))) {
          return value;
        }
      }
    }

    if (item.imageVideo?.aiGenerate?.url != null &&
        item.imageVideo!.aiGenerate!.url.isNotEmpty) {
      return item.imageVideo!.aiGenerate!.url;
    }

    return null;
  }

  bool _isVideoFile(WalletData item) {
    if (item.imageVideo?.otherData != null) {
      final otherData = item.imageVideo!.otherData!;

      if (otherData['videos'] != null && otherData['videos'] is List) {
        final videos = otherData['videos'] as List;
        return videos.isNotEmpty;
      }

      final url = _getImageUrl(item);
      if (url != null) {
        return url.contains('.mp4') || url.contains('.mov') ||
            url.contains('.avi') || url.contains('.webm') ||
            url.contains('.mkv') || url.contains('video');
      }
    }
    return false;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}