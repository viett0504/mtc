import 'dart:async';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/presentation/video/controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/bottom_navigation_bar.dart';
import 'package:flick_video_player/flick_video_player.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class VideoPage extends StatefulWidget {
  final Lesson lesson;
  final int channelId;

  const VideoPage({super.key, required this.lesson, required this.channelId});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  late final VideoPageController _controller;
  FlickManager? _flickManager;
  bool _isPlaying = false;
  bool _showControls = false;
  Timer? _hideControlsTimer;
  Timer? _ticker;
  Timer? _reportTimer;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(VideoPageController());
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    final videoUrl = widget.lesson.url;
    if (videoUrl != null && videoUrl.isNotEmpty) {
      final controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      await controller.initialize();

      // Gán vào FlickManager trước khi play
      _flickManager = FlickManager(videoPlayerController: controller);

      // Seek tới thời gian đã xem trước đó
      final progress = widget.lesson.videoProgress?.toInt() ?? 0;
      await controller.seekTo(Duration(seconds: progress));

      // Chờ một chút để ổn định
      await Future.delayed(const Duration(milliseconds: 200));
      await controller.play();

      // Bắt đầu update UI mỗi giây
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });

      // Gửi API mỗi 10 giây
      _reportTimer?.cancel();
      _reportTimer = Timer.periodic(const Duration(seconds: 10), (_) {
        final position = controller.value.position;
        final duration = controller.value.duration;

        // Dừng gửi nếu video đã phát xong
        if (position >= duration) {
          _controller.updateProgressVideo(
            widget.lesson.id ?? 0,
            position.inSeconds.toDouble(),
          );
          _reportTimer?.cancel();
          return;
        }

        if (widget.lesson.id != 0) {
          _controller.updateProgressVideo(
            widget.lesson.id ?? 0,
            position.inSeconds.toDouble(),
          );
        }
      });

      setState(() {
        _isPlaying = true;
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _reportTimer?.cancel();
    _hideControlsTimer?.cancel();
    _flickManager?.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });

    _hideControlsTimer?.cancel();
    if (_showControls) {
      _hideControlsTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showControls = false;
          });
        }
      });
    }
  }

  void _togglePlayPause() async {
    final controller = _flickManager?.flickVideoManager?.videoPlayerController;
    if (controller == null || !controller.value.isInitialized) return;

    if (_isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }

    setState(() {
      _isPlaying = !_isPlaying;
    });

    _toggleControls();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _flickManager?.flickVideoManager?.videoPlayerController;

    final isReady = controller?.value.isInitialized == true;

    return Scaffold(
      appBar: CustomAppBar(widget.lesson.name ?? ''),
      bottomNavigationBar: BottomNavigationWidget(
        title: 'Làm bài thi',
        onPress: () {
          _controller.goToPage(widget.channelId, widget.lesson.id ?? 0, true);
        },
      ),
      body: (isReady && _flickManager != null)
          ? SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _toggleControls,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          FlickVideoPlayer(
                            flickManager: _flickManager!,
                            flickVideoWithControls: FlickVideoWithControls(
                              controls: const SizedBox.shrink(),
                              videoFit: BoxFit.fitWidth,
                              backgroundColor: AppColors.background,
                              textStyle: TextStyles.title2.copyWith(color: AppColors.primary),
                              iconThemeData: const IconThemeData(color: AppColors.primary),
                              closedCaptionTextStyle: TextStyles.title2.copyWith(color: AppColors.primary),
                            ),
                          ),
                          if (_showControls)
                            Positioned(
                              bottom: 16,
                              left: 16,
                              right: 16,
                              child: _buildBottomControls(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildBottomControls() {
    final controller = _flickManager?.flickVideoManager?.videoPlayerController;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }

    final position = controller.value.position;
    final duration = controller.value.duration;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            // Nút play/pause
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(100),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 28,
                ),
                color: Colors.white,
                onPressed: _togglePlayPause,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatDuration(position),
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                ),
                child: Slider(
                  value: position.inMilliseconds.clamp(0, duration.inMilliseconds).toDouble(),
                  max: duration.inMilliseconds.toDouble(),
                  activeColor: Colors.red,
                  inactiveColor: Colors.red.withAlpha(80),
                  onChanged: null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatDuration(duration),
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
