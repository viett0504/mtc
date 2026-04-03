import 'dart:math' as Math;

import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class FileBox extends StatelessWidget {
  final String fileName;
  final int fileSizeInBytes;
  final VoidCallback? onTap;
  final double? progress;
  final IconData? iconData;

  const FileBox(
      {super.key,
      required this.fileName,
      required this.fileSizeInBytes,
      this.onTap,
      this.progress,
      this.iconData});

  @override
  Widget build(BuildContext context) {
    final fileSizeKB = (fileSizeInBytes / 1024).toStringAsFixed(2);
    final bool isDownloading = progress != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isDownloading
                    ? Icons.downloading_rounded
                    : Icons.insert_drive_file,
                color:
                    isDownloading ? Colors.blueAccent : const Color(0xFF8D2929),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fileName, style: TextStyles.caption2),
                    const SizedBox(height: 4),
                    Text(
                      isDownloading ? 'Đang tải...' : '$fileSizeKB KB',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color:
                            isDownloading ? Colors.blueAccent : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              isDownloading
                  ? Text(
                      '${(progress! * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    )
                  : IconButton(
                      icon: Icon(iconData ?? Icons.remove_red_eye),
                      onPressed: onTap,
                    ),
            ],
          ),
          if (isDownloading)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade200,
                  color: Colors.blueAccent,
                  minHeight: 5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String formatBytes(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    final i = (Math.log(bytes) / Math.log(1024)).floor();
    return ((bytes / Math.pow(1024, i)).toStringAsFixed(2)) + ' ' + suffixes[i];
  }
}
