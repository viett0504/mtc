import 'package:flutter/material.dart';

class SleekHorizontalProgress extends StatelessWidget {
  final double progress;
  final Color primaryColor;
  final Color secondaryColor;

  const SleekHorizontalProgress({
    super.key,
    required this.progress,
    // Đã loại bỏ logoAsset
    this.primaryColor = const Color(0xFF4C7FFF), // Màu xanh lam hiện đại
    this.secondaryColor = const Color(0xFF00C3FF), // Màu xanh cyan/hồng nhẹ
  });

  @override
  Widget build(BuildContext context) {
    // Đảm bảo progress nằm trong khoảng [0.0, 1.0]
    final safeProgress = progress.clamp(0.0, 1.0);
    final percentage = (safeProgress * 100).toInt();

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.all(12),
        // Cập nhật padding để cân đối hơn khi không có logo
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12), // Bo góc lớn hơn, mềm mại hơn
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.15), // Bóng đổ dựa trên màu chính
              blurRadius: 12,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Tiêu đề/Ngữ cảnh (thay thế cho logo)
            Text(
              'Tình trạng hoàn thành',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.grey[800],
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),

            // Percentage display
            ShaderMask(
              // Hiệu ứng gradient cho số phần trăm
              shaderCallback: (bounds) => LinearGradient(
                colors: [primaryColor, secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$percentage',
                    style: const TextStyle(
                      fontSize: 32, // Kích thước lớn hơn
                      fontWeight: FontWeight.w900,
                      color: Colors.white, // Màu trắng để ShaderMask hiển thị
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32), // Tăng khoảng cách trước thanh progress

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 6,
                child: Stack(
                  children: [
                    // Thanh nền (background)
                    Container(
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1), // Nền mờ của màu chính
                      ),
                    ),
                    // Thanh tiến trình (filled bar)
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: safeProgress,
                      child: Container(
                        decoration: BoxDecoration(
                          // Gradient chuyển màu cho thanh progress
                          gradient: LinearGradient(
                            colors: [primaryColor, secondaryColor],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                        // Hiệu ứng ánh sáng/lung linh (shine effect)
                        child: OverflowBox(
                          maxWidth: double.infinity,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withOpacity(0.5),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.5, 1.0],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12), // Giảm khoảng cách

            // Status text
            Text(
              safeProgress == 1.0 ? 'Hoàn thành!' : 'Đang xử lý dữ liệu...',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
