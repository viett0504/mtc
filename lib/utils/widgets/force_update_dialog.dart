import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class ForceUpdateDialog extends StatefulWidget {
  final String currentVersion;
  final String requiredVersion;
  final String latestVersion;
  final String updateUrl;
  final String message;

  const ForceUpdateDialog({
    super.key,
    required this.currentVersion,
    required this.requiredVersion,
    required this.latestVersion,
    required this.updateUrl,
    this.message = '',
  });

  factory ForceUpdateDialog.simple({
    required String version,
    required String updateUrl,
  }) {
    return ForceUpdateDialog(
      currentVersion: '0.0.0',
      requiredVersion: version,
      latestVersion: version,
      updateUrl: updateUrl,
    );
  }

  @override
  State<ForceUpdateDialog> createState() => _ForceUpdateDialogState();
}

class _ForceUpdateDialogState extends State<ForceUpdateDialog> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _rocketAnimation;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeIn)),
    );

    _rocketAnimation = Tween<Offset>(
      begin: const Offset(0, -1.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Bạn cần cập nhật ứng dụng để tiếp tục sử dụng'),
              backgroundColor: Colors.orange[700],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      },
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: _buildDialogContent(context),
          ),
        ),
      ),
    );
  }

  Widget _buildDialogContent(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = screenWidth - 20; // Giảm từ 0.88 xuống 0.80

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: dialogWidth,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12), // Giảm từ 32 xuống 24
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 40,
                offset: const Offset(0, 20),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SlideTransition(
                position: _rocketAnimation,
                child: Container(
                  height: 140, // Giảm từ 200 xuống 140
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary.withValues(alpha: 0.12),
                        AppColors.primary.withValues(alpha: 0.05),
                        Colors.white,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24), // Giảm từ 32 xuống 24
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -40, // Giảm từ -50
                        right: -40,
                        child: Container(
                          width: 100, // Giảm từ 150
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -20, // Giảm từ -30
                        left: -20,
                        child: Container(
                          width: 70, // Giảm từ 100
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(alpha: 0.05),
                          ),
                        ),
                      ),
                      // Rocket - nhỏ hơn
                      Center(
                        child: SvgPicture.asset(
                          Assets.images.imgUpdateVersion.path,
                          height: 110, // Giảm từ 160 xuống 110
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), // Giảm padding
                child: Column(
                  children: [
                    const Text(
                      'Phiên bản không được hỗ trợ',
                      style: TextStyle(
                        fontSize: 20, // Giảm từ 24
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 10), // Giảm từ 14

                    // Message - nhỏ hơn
                    Text(
                      widget.message.isNotEmpty
                          ? widget.message
                          : 'Để đảm bảo trải nghiệm tốt nhất, vui lòng cập nhật lên phiên bản mới nhất.',
                      style: TextStyle(
                        fontSize: 13, // Giảm từ 15
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 18), // Giảm từ 24

                    // Version info - compact hơn
                    Container(
                      padding: const EdgeInsets.all(14), // Giảm từ 18
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(14), // Giảm từ 18
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        children: [
                          _buildVersionRow(
                            'Phiên bản hiện tại',
                            widget.currentVersion,
                            Icons.smartphone,
                            Colors.grey[600]!,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10), // Giảm từ 12
                            child: Row(
                              children: [
                                Expanded(
                                  child: Divider(color: Colors.grey[300], thickness: 1),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Icon(
                                    Icons.arrow_downward_rounded,
                                    size: 14, // Giảm từ 16
                                    color: Colors.grey[400],
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: Colors.grey[300], thickness: 1),
                                ),
                              ],
                            ),
                          ),
                          _buildVersionRow(
                            'Phiên bản cần cập nhật',
                            widget.latestVersion,
                            Icons.rocket_launch_rounded,
                            AppColors.primary,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20), // Giảm từ 28

                    SizedBox(
                      width: double.infinity,
                      height: 48, // Giảm từ 56
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14), // Giảm từ 16
                          ),
                          elevation: 0,
                          shadowColor: AppColors.primary.withValues(alpha: 0.4),
                        ),
                        onPressed: _isUpdating ? null : _handleUpdate,
                        child: _isUpdating
                            ? const SizedBox(
                                width: 22, // Giảm từ 24
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.system_update_alt_rounded, size: 20), // Giảm từ 24
                                  SizedBox(width: 8),
                                  Text(
                                    'Cập nhật ngay',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15, // Giảm từ 17
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 10), // Giảm từ 12
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 13, // Giảm từ 14
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Ứng dụng sẽ mở cửa hàng ứng dụng',
                          style: TextStyle(
                            fontSize: 11, // Giảm từ 12
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVersionRow(String label, String version, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6), // Giảm từ 8
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8), // Giảm từ 10
          ),
          child: Icon(icon, size: 16, color: color), // Giảm từ 18
        ),
        const SizedBox(width: 10), // Giảm từ 12
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11, // Giảm từ 12
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'v$version',
                style: TextStyle(
                  fontSize: 14, // Giảm từ 16
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleUpdate() async {
    setState(() => _isUpdating = true);

    try {
      final uri = Uri.parse(widget.updateUrl);

      if (await canLaunchUrl(uri)) {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (!launched && mounted) {
          _showErrorSnackBar('Không thể mở cửa hàng ứng dụng');
        }
      } else {
        if (mounted) {
          _showErrorSnackBar('Link cập nhật không hợp lệ');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Có lỗi xảy ra. Vui lòng thử lại');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
