import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'dart:io' show Platform;

class ContentCulture extends StatefulWidget {
  final IdName culture;

  const ContentCulture({super.key, required this.culture});

  @override
  State<ContentCulture> createState() => _ContentCultureState();
}

class _ContentCultureState extends State<ContentCulture> {
  late YoutubePlayerController _controller;
  late PlayerState playerState;
  late YoutubeMetaData videoMetaData;
  bool _isPlayerReady = false;

  @override
  void initState() {
    super.initState();

    // Cho phép xoay màn hình (hoạt động trên cả iOS và Android)
    _setOrientation([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    final videoId = YoutubePlayer.convertUrlToId(
      "https://youtu.be/_UiIaL--2V4",
    );

    _controller = YoutubePlayerController(
      initialVideoId: videoId ?? "",
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        disableDragSeek: false,
        loop: false,
        isLive: false,
        forceHD: false,
        enableCaption: true,
        hideControls: false,
        controlsVisibleAtStart: true,
        useHybridComposition: true,
      ),
    )..addListener(listener);

    videoMetaData = const YoutubeMetaData();
    playerState = PlayerState.unknown;
  }

  // Hàm helper để set orientation an toàn
  void _setOrientation(List<DeviceOrientation> orientations) {
    SystemChrome.setPreferredOrientations(orientations);

    // Trên iOS, có thể cần thêm delay nhỏ
    if (Platform.isIOS) {
      Future.delayed(const Duration(milliseconds: 100), () {
        SystemChrome.setPreferredOrientations(orientations);
      });
    }
  }

  void listener() {
    if (_isPlayerReady && mounted && !_controller.value.isFullScreen) {
      setState(() {
        playerState = _controller.value.playerState;
        videoMetaData = _controller.metadata;
      });
    }
  }

  @override
  void deactivate() {
    _controller.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    // Khôi phục về chế độ dọc khi thoát
    _setOrientation([DeviceOrientation.portraitUp]);
    _controller.dispose();
    super.dispose();
  }

  // Hàm xoay màn hình thủ công
  void _toggleOrientation(bool isCurrentlyLandscape) {
    if (isCurrentlyLandscape) {
      _setOrientation([DeviceOrientation.portraitUp]);
    } else {
      _setOrientation([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;

    return YoutubePlayerBuilder(
      onExitFullScreen: () {
        _setOrientation([DeviceOrientation.portraitUp]);
        // Ẩn status bar khi thoát fullscreen (iOS)
        SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.manual,
          overlays: SystemUiOverlay.values,
        );
      },
      onEnterFullScreen: () {
        _setOrientation([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        // Ẩn status bar khi vào fullscreen (iOS)
        SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.immersiveSticky,
        );
      },
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: Colors.red,
        progressColors: const ProgressBarColors(
          playedColor: Colors.red,
          handleColor: Colors.redAccent,
          bufferedColor: Colors.grey,
          backgroundColor: Colors.black26,
        ),
        topActions: <Widget>[
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              _controller.metadata.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16.0,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          // Nút xoay màn hình
          IconButton(
            icon: Icon(
              isLandscape ? Icons.screen_lock_portrait : Icons.screen_lock_landscape,
              color: Colors.white,
              size: 25.0,
            ),
            onPressed: () => _toggleOrientation(isLandscape),
          ),
        ],
        bottomActions: [
          const CurrentPosition(),
          const ProgressBar(
            isExpanded: true,
            colors: ProgressBarColors(
              playedColor: Colors.red,
              handleColor: Colors.redAccent,
            ),
          ),
          const RemainingDuration(),
          const PlaybackSpeedButton(),
          FullScreenButton(
            controller: _controller,
            color: Colors.white,
          ),
        ],
        aspectRatio: 16 / 9,
        onReady: () {
          _isPlayerReady = true;
          _controller.play();
        },
        onEnded: (data) {
          setState(() {});
        },
      ),
      builder: (context, player) {
        if (isLandscape) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: player,
                ),
              ),
            ),
          );
        }
        return Scaffold(
          appBar: CustomAppBar(widget.culture.name ?? "Nội dung văn hoá"),
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(left: 18, right: 18, top: 18, bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Image.asset(Assets.images.logoOriginal.path)),
                Text(
                  "Giới thiệu chung",
                  style: TextStyles.heading2.copyWith(color: const Color(0xff8D2929)),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 8),
                const Text(
                  "Công ty cổ phần Thịnh Cường được thành lập vào tháng 07 năm 2001 dưới tên là Công ty TNHH Thịnh Cường. Công ty chính thức đổi tên thành Công ty cổ phần Thịnh Cường vào ngày 01 tháng 08 năm 2007. Đến nay, Thịnh Cường đã chính thức hoạt động được 23 năm với trụ sở chính tại thôn Tân Phú, xã Sơn Đông, thị xã Sơn Tây, thành phố Hà Nội. Cùng với sự phát triển của nền kinh tế Việt Nam, Thịnh Cường không ngừng mở rộng quy mô, tăng cường nguồn lực và phát triển thêm các lĩnh vực kinh doanh để đáp ứng nhu cầu thị trường.",
                  style: TextStyles.title,
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 20),

                // Video player
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: player,
                ),

                const SizedBox(height: 20),
                const Text(
                  "Thông tin liên hệ: ",
                  style: TextStyles.heading2,
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 8),
                const Text(
                  "Địa chỉ: Thôn Tân Phú, xã Sơn Đông, thị xã Sơn Tây, Hà Nội",
                  style: TextStyles.title,
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 8),
                const Text(
                  "Điện thoại: 02433.610.396",
                  style: TextStyles.title,
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 8),
                const Text(
                  "Email: tapdoanthinhcuong@thinhcuong.com.vn",
                  style: TextStyles.title,
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    launchUrl(Uri.parse("https://thinhcuong.com.vn/"));
                  },
                  child: Text(
                    "Website: thinhcuong.com.vn",
                    style: TextStyles.title.copyWith(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
