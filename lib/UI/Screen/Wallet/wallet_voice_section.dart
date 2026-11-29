import 'package:flutter/material.dart';
import 'package:glimmcatcher/UI/Screen/Wallet/models/wallet_data.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/service/wallet_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:math';


class WalletVoiceScreen extends StatefulWidget {
  final List<WalletData> walletData;
  final Function(String)? onItemDeleted;

  const WalletVoiceScreen({
    super.key,
    required this.walletData,
    this.onItemDeleted,
  });

  @override
  State<WalletVoiceScreen> createState() => _WalletVoiceScreenState();
}

class _WalletVoiceScreenState extends State<WalletVoiceScreen>
    with TickerProviderStateMixin {
  static const String baseUrl = 'https://glimmcatcher-backend.onrender.com';

  int? playingIndex;
  AudioPlayer? _audioPlayer;
  Duration currentDuration = Duration.zero;
  Duration totalDuration = Duration.zero;
  bool _isInitialized = false;
  late AnimationController _waveAnimationController;

  // Local copy of wallet data that can be modified
  late List<WalletData> _localWalletData;
  bool _isDeleting = false;

  // Audio visualization data
  List<double> _frequencyData = List.filled(15, 0.0);
  Timer? _visualizationTimer;
  Random _random = Random();

  @override
  void initState() {
    super.initState();
    _localWalletData = List.from(widget.walletData);
    _initializePlayer();
    _waveAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  Future<void> _initializePlayer() async {
    try {
      await _requestPermissions();
      _audioPlayer = AudioPlayer();

      // Listen to player state changes
      _audioPlayer!.playerStateStream.listen((state) {
        if (mounted) {
          if (state.processingState == ProcessingState.completed) {
            setState(() {
              playingIndex = null;
              currentDuration = Duration.zero;
              totalDuration = Duration.zero;
            });
            _stopVisualization();
          } else if (state.processingState == ProcessingState.ready &&
              state.playing) {
            _startFrequencyVisualization();
          }
        }
      });

      // Listen to position changes
      _audioPlayer!.positionStream.listen((position) {
        if (mounted) {
          setState(() {
            currentDuration = position;
          });
        }
      });

      // Listen to duration changes
      _audioPlayer!.durationStream.listen((duration) {
        if (mounted) {
          setState(() {
            totalDuration = duration ?? Duration.zero;
          });
        }
      });

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Error initializing audio player: $e');
      _showError('Failed to initialize audio player');
    }
  }

  Future<void> _requestPermissions() async {
    try {
      final permissions = [
        Permission.audio,
        Permission.storage,
      ];

      final statuses = await permissions.request();

      for (var permission in permissions) {
        if (statuses[permission] != PermissionStatus.granted) {
          print('Permission ${permission.toString()} was denied');
        }
      }
    } catch (e) {
      print('Error requesting permissions: $e');
    }
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    _waveAnimationController.dispose();
    _visualizationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    final voiceEntries = _localWalletData.where((item) => item.type == 'voice').toList();

    if (voiceEntries.isEmpty) {
      return Center(
        child: Text(
          'No voice recordings found',
          style: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Stack(
      children: [
        ListView.builder(
          itemCount: voiceEntries.length,
          itemBuilder: (context, index) {
            final item = voiceEntries[index];
            final isPlaying = playingIndex == index;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: GestureDetector(
                // Add long press for delete functionality
                onLongPress: () => _showDeleteConfirmation(item, index),
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDB92FE), Color(0xFFFBC774)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(height / 100),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => _showVoiceDialog(item),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _getVoiceTitle(item),
                                        style: GoogleFonts.urbanist(
                                          fontWeight: FontWeight.w600,
                                          fontSize: height / 44,
                                        ),
                                      ),
                                      SizedBox(height: height / 200),
                                      Row(
                                        children: [
                                          ShaderMask(
                                            shaderCallback: (bounds) => LinearGradient(
                                              colors: AppColors.gradiantColors,
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ).createShader(bounds),
                                            child: const Icon(
                                              Icons.calendar_month,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          GradientText(
                                            _formatDate(item.createdAt),
                                            colors: AppColors.gradiantColors,
                                            style: GoogleFonts.urbanist(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          )
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // Simple waveform visualization
                              Container(
                                height: height / 24,
                                width: width / 3,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.grey.shade100,
                                ),
                                child: isPlaying ?
                                _buildAnimatedWaveform() :
                                _buildStaticWaveform(),
                              ),
                              const SizedBox(width: 12),
                              // Play/Pause Button
                              GestureDetector(
                                onTap: _getVoiceUrl(item) != null ? () => _handlePlayPause(index, item) : null,
                                child: Opacity(
                                  opacity: _getVoiceUrl(item) != null ? 1.0 : 0.5,
                                  child: ShaderMask(
                                    shaderCallback: (bounds) => LinearGradient(
                                      colors: AppColors.gradiantColors,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ).createShader(bounds),
                                    child: Icon(
                                      size: height / 24,
                                      isPlaying ? Icons.pause_circle : Icons.play_circle,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              // Remove the delete icon from here
                            ],
                          ),
                          // Progress bar for playing audio
                          if (isPlaying && totalDuration.inMilliseconds > 0) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  _formatDuration(currentDuration),
                                  style: GoogleFonts.urbanist(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                                Expanded(
                                  child: Slider(
                                    value: currentDuration.inMilliseconds.toDouble().clamp(
                                        0.0,
                                        totalDuration.inMilliseconds.toDouble()
                                    ),
                                    max: totalDuration.inMilliseconds.toDouble(),
                                    onChanged: (value) {
                                      _audioPlayer?.seek(Duration(milliseconds: value.toInt()));
                                    },
                                    activeColor: AppColors.themeColor,
                                    inactiveColor: Colors.grey.shade300,
                                  ),
                                ),
                                Text(
                                  _formatDuration(totalDuration),
                                  style: GoogleFonts.urbanist(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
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
            'Delete Voice Recording',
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
                'Are you sure you want to delete this voice recording?',
                style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(
                'Title: ${_getVoiceTitle(item)}',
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
                        'Tip: Long press on any voice item to delete',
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
                _deleteVoiceItem(item, index);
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

  // Delete voice item - Updated to get token from TokenService
  Future<void> _deleteVoiceItem(WalletData item, int index) async {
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
      // Stop playing if this item is currently playing
      if (playingIndex == index) {
        await _pauseVoice();
        setState(() {
          playingIndex = null;
        });
      }

      // Call delete API with token from TokenService
      bool success = await WalletService.deleteWalletItem(
        token: authToken,
        itemId: item.id,
      );

      if (success) {
        setState(() {
          _localWalletData.removeWhere((data) => data.id == item.id);
          _isDeleting = false;

          // Adjust playing index if necessary
          if (playingIndex != null && playingIndex! > index) {
            playingIndex = playingIndex! - 1;
          }
        });

        _showSuccess('Voice recording deleted successfully');

        // Call callback if provided
        widget.onItemDeleted?.call(item.id);
      } else {
        setState(() {
          _isDeleting = false;
        });
        _showError('Failed to delete voice recording');
      }
    } catch (e) {
      setState(() {
        _isDeleting = false;
      });
      _showError('Error deleting voice recording: ${e.toString()}');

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

  // Real-time frequency-based waveform
  Widget _buildAnimatedWaveform() {
    return AnimatedBuilder(
      animation: _waveAnimationController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(15, (index) {
            final baseHeight = 5.0;
            final frequencyMultiplier = _frequencyData[index];
            final animatedHeight = baseHeight + (frequencyMultiplier * 15);

            return AnimatedContainer(
              duration: Duration(milliseconds: 50),
              width: 2,
              height: animatedHeight.clamp(3.0, 20.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1),
                gradient: LinearGradient(
                  colors: AppColors.gradiantColors,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            );
          }),
        );
      },
    );
  }

  // Static waveform
  Widget _buildStaticWaveform() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(15, (index) {
        return Container(
          width: 2,
          height: 5 + (index % 4) * 2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1),
            color: Colors.grey.shade400,
          ),
        );
      }),
    );
  }

  String _getVoiceTitle(WalletData item) {
    if (item.voice?.title != null && item.voice!.title.isNotEmpty) {
      return item.voice!.title;
    }
    return 'Voice Recording';
  }

  String? _getVoiceUrl(WalletData item) {
    final rawUrl = item.voice?.voiceLink?.url;
    if (rawUrl == null || rawUrl.isEmpty) {
      return null;
    }

    if (rawUrl.startsWith('http://') || rawUrl.startsWith('https://')) {
      return rawUrl;
    }

    final cleanPath = rawUrl.startsWith('/') ? rawUrl.substring(1) : rawUrl;
    return '$baseUrl/$cleanPath';
  }

  Future<void> _handlePlayPause(int index, WalletData item) async {
    if (!_isInitialized || _audioPlayer == null) {
      _showError('Audio player not initialized');
      return;
    }

    if (playingIndex == index) {
      await _pauseVoice();
      setState(() {
        playingIndex = null;
        _waveAnimationController.stop();
      });
    } else {
      await _playVoice(index, item);
    }
  }

  Future<void> _playVoice(int index, WalletData item) async {
    final voiceUrl = _getVoiceUrl(item);

    if (voiceUrl == null || voiceUrl.isEmpty) {
      _showError('Voice URL not available');
      return;
    }

    if (!_isValidUrl(voiceUrl)) {
      _showError('Invalid voice URL format');
      return;
    }

    setState(() {
      playingIndex = index;
    });

    try {
      if (_audioPlayer!.playing) {
        await _audioPlayer!.stop();
        _stopVisualization();
      }

      print('Attempting to play voice from URL: $voiceUrl');
      await _audioPlayer!.setUrl(voiceUrl);
      await _audioPlayer!.play();
      _startFrequencyVisualization();
      print('Successfully playing voice from URL: $voiceUrl');

    } catch (e) {
      setState(() {
        playingIndex = null;
        currentDuration = Duration.zero;
        totalDuration = Duration.zero;
      });

      _stopVisualization();
      print('Error playing voice: $e');
      _showError('Failed to play voice: ${e.toString()}');
    }
  }

  Future<void> _pauseVoice() async {
    try {
      if (_audioPlayer != null && _audioPlayer!.playing) {
        await _audioPlayer!.pause();
        _stopVisualization();
      }
    } catch (e) {
      print('Error pausing voice: $e');
    }
  }

  bool _isValidUrl(String url) {
    try {
      Uri uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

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

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  void _showVoiceDialog(WalletData item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Voice Recording Details',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Title: ${item.voice?.title ?? 'Unknown'}',
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Text(
                  'Date: ${_formatDate(item.createdAt)}',
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w400),
                ),
                const SizedBox(height: 10),
                Text(
                  'ID: ${item.voice?.id ?? 'N/A'}',
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w400),
                ),
                if (_getVoiceUrl(item) != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Voice URL:',
                    style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _getVoiceUrl(item)!,
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                    ),
                  ),
                ],
                if (totalDuration.inMilliseconds > 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Duration: ${_formatDuration(totalDuration)}',
                    style: GoogleFonts.urbanist(fontWeight: FontWeight.w400),
                  ),
                ],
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
                          'Long press on voice item to delete',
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
            if (_getVoiceUrl(item) != null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _handlePlayPause(
                      _localWalletData.indexOf(item),
                      item
                  );
                },
                child: Text(
                  'Play Voice',
                  style: GoogleFonts.urbanist(
                    color: const Color(0xffFBE774),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: GoogleFonts.urbanist(
                  color: const Color(0xffFBE774),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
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

  void _startFrequencyVisualization() {
    _waveAnimationController.repeat();
    _visualizationTimer = Timer.periodic(Duration(milliseconds: 16), (timer) {
      if (_audioPlayer != null && _audioPlayer!.playing) {
        _updateFrequencyData();
      }
    });
  }

  void _stopVisualization() {
    _waveAnimationController.stop();
    _visualizationTimer?.cancel();
    setState(() {
      _frequencyData = List.filled(15, 0.0);
    });
  }

  void _updateFrequencyData() {
    if (mounted) {
      setState(() {
        for (int i = 0; i < _frequencyData.length; i++) {
          double baseFreq = _generateRealisticFrequency(i);
          _frequencyData[i] = (_frequencyData[i] * 0.7) + (baseFreq * 0.3);
        }
      });
    }
  }

  double _generateRealisticFrequency(int bandIndex) {
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;

    if (bandIndex < 3) {
      return 0.3 + 0.7 * sin(time * 2 + bandIndex * 0.5).abs() *
          (0.5 + 0.5 * _random.nextDouble());
    } else if (bandIndex < 8) {
      return 0.2 + 0.8 * sin(time * 4 + bandIndex * 0.3).abs() *
          (0.6 + 0.4 * _random.nextDouble());
    } else {
      return 0.1 + 0.9 * sin(time * 8 + bandIndex * 0.2).abs() *
          (0.4 + 0.6 * _random.nextDouble());
    }
  }
}