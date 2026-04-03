import 'dart:io';
import 'package:base_getx/presentation/in_out/hour_edit/widget/image_count_chip.dart';
import 'package:base_getx/presentation/in_out/hour_edit/widget/image_preview_grid.dart';
import 'package:base_getx/presentation/in_out/hour_edit/widget/image_preview_screen.dart';
import 'package:base_getx/presentation/in_out/hour_edit/widget/image_upload_button.dart';
import 'package:base_getx/presentation/in_out/hour_edit/widget/image_upload_header.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploadBox extends StatefulWidget {
  final List<XFile>? images;

  const ImageUploadBox({super.key, this.images});

  @override
  State<ImageUploadBox> createState() => _ImageUploadBoxState();
}

class _ImageUploadBoxState extends State<ImageUploadBox> {
  final ImagePicker _picker = ImagePicker();
  final int maxTotalSizeInBytes = 5 * 1024 * 1024;

  Future<int> _getTotalSize() async {
    int totalSize = 0;
    if (widget.images == null) return 0;
    for (var image in widget.images!) {
      final file = File(image.path);
      totalSize += await file.length();
    }
    return totalSize;
  }

  Future<void> _pickImages() async {
    final List<XFile> picked = await _picker.pickMultiImage(
      imageQuality: 90, // hoặc 90 nếu bạn muốn gần như ảnh gốc
      maxWidth: 2048, // giới hạn chiều rộng để tránh ảnh quá nặng
      maxHeight: 2048, // giữ tỉ lệ ảnh, tránh ảnh khổng lồ
    );

    if (picked.isEmpty) return;
    if (widget.images == null) return; // Đảm bảo images list đã được khởi tạo

    int currentTotalSize = await _getTotalSize();
    List<XFile> validImages = [];
    int newImagesSize = 0;

    for (var image in picked) {
      final file = File(image.path);
      final fileSize = await file.length();

      if (currentTotalSize + newImagesSize + fileSize <= maxTotalSizeInBytes) {
        validImages.add(image);
        newImagesSize += fileSize;
      }
    }

    if (validImages.isEmpty && mounted) {
      _showErrorDialog(
        'Không thể thêm ảnh',
        'Tổng dung lượng ảnh vượt quá 5MB. Vui lòng chọn ảnh có dung lượng nhỏ hơn.',
      );
      return;
    }

    if (validImages.length < picked.length && mounted) {
      _showErrorDialog(
        'Đã thêm ${validImages.length}/${picked.length} ảnh',
        'Một số ảnh không được thêm do vượt quá giới hạn 5MB.',
      );
    }

    if (validImages.isNotEmpty) {
      setState(() {
        widget.images!.addAll(validImages);
      });
    }
  }

  void _removeImage(int index) {
    if (widget.images == null) return;
    setState(() {
      widget.images!.removeAt(index);
    });
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
          ],
        ),
        content: Text(message, style: const TextStyle(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _onSelectedImage(int index, String imagePath) {
    ImagePreviewDialog.show(
      context,
      imagePath: imagePath,
      currentIndex: index,
      xFileImages: widget.images ?? [],
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageList = widget.images ?? [];
    final imageCount = imageList.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ImageUploadHeader(
          imageCount: imageCount,
          totalSizeFuture: _getTotalSize(),
          maxTotalSizeInBytes: maxTotalSizeInBytes,
        ),
        const SizedBox(height: 12),
        ImageUploadButton(
          onTap: _pickImages,
        ),
        if (imageCount > 0) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ImageCountChip(imageCount: imageCount),
          ),
        ],
        if (imageCount > 0) ...[
          const SizedBox(height: 16),
          ImagePreviewGrid(
            images: imageList,
            onRemoveImage: _removeImage,
            onSelectedImage: _onSelectedImage,
          ),
        ],
      ],
    );
  }
}
