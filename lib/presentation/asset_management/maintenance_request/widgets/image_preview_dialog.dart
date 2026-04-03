import 'dart:convert';
import 'dart:io';

import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

// Enum để xác định kiểu nguồn ảnh
enum _ImageType { file, network, memory }

// Class wrapper để xử lý cả 2 loại nguồn ảnh
class _ImageSource {
  final String path;
  final _ImageType type;
  final String? name;

  _ImageSource({
    required this.path,
    required this.type,
    this.name,
  });

  // Factory từ XFile
  factory _ImageSource.fromXFile(XFile file) {
    return _ImageSource(
      path: file.path,
      type: _ImageType.file,
      name: file.name,
    );
  }
}

class ImagePreviewDialog {
  static void show(
    BuildContext context, {
    // Nguồn ảnh local files
    String? imagePath,
    List<XFile>? xFileImages,

    // Nguồn ảnh network
    String? imageUrl,
    List<ImageUrl>? imageUrls,
    int currentIndex = 0,
  }) {
    // Đảm bảo có ít nhất một nguồn ảnh được cung cấp
    assert(
      imagePath != null ||
          (xFileImages != null && xFileImages.isNotEmpty) ||
          imageUrl != null ||
          (imageUrls != null && imageUrls.isNotEmpty),
      'Phải cung cấp ít nhất một nguồn hình ảnh (imagePath, xFileImages, imageUrl hoặc imageUrls).',
    );

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.95),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return _ImagePreviewDialogContent(
          imagePath: imagePath,
          xFileImages: xFileImages,
          imageUrl: imageUrl,
          imageUrls: imageUrls,
          currentIndex: currentIndex,
          animation: animation,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ),
          child: child,
        );
      },
    );
  }
}

class _ImagePreviewDialogContent extends StatefulWidget {
  final String? imagePath;
  final List<XFile>? xFileImages;
  final String? imageUrl;
  final List<ImageUrl>? imageUrls;
  final int currentIndex;
  final Animation<double> animation;

  const _ImagePreviewDialogContent({
    required this.currentIndex,
    required this.animation,
    this.imagePath,
    this.xFileImages,
    this.imageUrl,
    this.imageUrls,
  });

  @override
  State<_ImagePreviewDialogContent> createState() =>
      _ImagePreviewDialogContentState();
}

class _ImagePreviewDialogContentState
    extends State<_ImagePreviewDialogContent> {
  late PageController _pageController;
  late int _currentPage;
  bool _showControls = true;
  late List<_ImageSource> _imageSources;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.currentIndex;
    _pageController = PageController(initialPage: widget.currentIndex);
    _imageSources = _buildImageSources();
  }

  // Xây dựng danh sách nguồn ảnh thống nhất
  List<_ImageSource> _buildImageSources() {
    // Ưu tiên: imageUrls > xFileImages > imageUrl > imagePath
    if (widget.imageUrls != null && widget.imageUrls!.isNotEmpty) {
      return widget.imageUrls!.map((imageUrl) {
        final path = imageUrl.url ?? '';
        // Kiểm tra xem có phải base64 không. JPEG base64 thường bắt đầu bằng /9j/
        final bool isBase64 = path.length > 200 ||
            path.startsWith('/9j/') ||
            path.startsWith('iVBORw') ||
            path.startsWith('data:image') ||
            (!path.startsWith('http') &&
                !path.startsWith('/') &&
                path.length > 30);
        return _ImageSource(
          path: path,
          type: isBase64 ? _ImageType.memory : _ImageType.network,
          name: imageUrl.name,
        );
      }).toList();
    } else if (widget.xFileImages != null && widget.xFileImages!.isNotEmpty) {
      return widget.xFileImages!
          .map((xFile) => _ImageSource.fromXFile(xFile))
          .toList();
    } else if (widget.imageUrl != null) {
      final path = widget.imageUrl!;
      final bool isBase64 = path.length > 200 ||
          path.startsWith('/9j/') ||
          path.startsWith('iVBORw') ||
          path.startsWith('data:image') ||
          (!path.startsWith('http') &&
              !path.startsWith('/') &&
              path.length > 30);
      return [
        _ImageSource(
          path: path,
          type: isBase64 ? _ImageType.memory : _ImageType.network,
        ),
      ];
    } else if (widget.imagePath != null) {
      return [
        _ImageSource(
          path: widget.imagePath!,
          type: _ImageType.file,
        ),
      ];
    }
    return [];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int totalImages = _imageSources.length;
    final bool hasMultipleImages = totalImages > 1;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: _toggleControls,
        child: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.only(top: 12),
          child: Stack(
            children: [
              // Main Image View
              Positioned.fill(
                child: hasMultipleImages
                    ? PageView.builder(
                        controller: _pageController,
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index;
                          });
                        },
                        itemCount: totalImages,
                        itemBuilder: (context, index) {
                          return _buildImageView(_imageSources[index]);
                        },
                      )
                    : _buildImageView(_imageSources[0]),
              ),

              // Close Button
              if (_showControls)
                Positioned(
                  top: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Image Name Display (nếu có)
              if (_showControls && _imageSources[_currentPage].name != null)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 80,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _imageSources[_currentPage].name!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),

              // Navigation Controls
              if (hasMultipleImages && _showControls)
                Positioned(
                  bottom: bottomPadding,
                  left: 0,
                  right: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Page Counter
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_currentPage + 1}/$totalImages',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Navigation Buttons & Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Previous Button
                          if (_currentPage > 0)
                            GestureDetector(
                              onTap: () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chevron_left,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            )
                          else
                            const SizedBox(width: 60),

                          // Dots Indicator (chỉ hiện khi <= 10 ảnh)
                          if (totalImages <= 10)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  totalImages,
                                  (index) => GestureDetector(
                                    onTap: () {
                                      _pageController.animateToPage(
                                        index,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      width: _currentPage == index ? 24 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: _currentPage == index
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(width: 16),

                          // Next Button
                          if (_currentPage < totalImages - 1)
                            GestureDetector(
                              onTap: () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chevron_right,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            )
                          else
                            const SizedBox(width: 44),
                        ],
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(
      BuildContext context, Object error, StackTrace? stackTrace) {
    return Container(
      color: Colors.transparent,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.broken_image_rounded,
              size: 64,
              color: Colors.white.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              'Không thể tải ảnh',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageView(_ImageSource source) {
    Widget imageWidget;

    if (source.type == _ImageType.file) {
      imageWidget = Image.file(
        File(source.path),
        fit: BoxFit.contain,
        width: double.infinity,
        errorBuilder: _buildErrorWidget,
      );
    } else if (source.type == _ImageType.memory) {
      try {
        final cleanBase64 = source.path.contains(',')
            ? source.path.split(',').last
            : source.path;
        imageWidget = Image.memory(
          base64Decode(cleanBase64.trim()),
          fit: BoxFit.contain,
          width: double.infinity,
          errorBuilder: _buildErrorWidget,
        );
      } catch (e) {
        imageWidget = _buildErrorWidget(context, e, null);
      }
    } else {
      imageWidget = Image.network(
        '${AppConstants.baseUrl}${source.path.replaceFirst(RegExp(r'^/'), '')}',
        fit: BoxFit.contain,
        width: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
              color: Colors.white,
            ),
          );
        },
        errorBuilder: _buildErrorWidget,
      );
    }

    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 4.0,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.transparent,
        child: Center(
          child: Hero(
            tag: 'image_preview_${source.path}',
            child: imageWidget,
          ),
        ),
      ),
    );
  }
}
