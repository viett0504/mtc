import 'dart:io';
import 'package:face_checkin_library/widget/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widget/app_bar.dart';

class ResultScreen extends StatelessWidget {
  final File frontImage;
  final double latitude;
  final double longitude;
  final Function registerFaceId;

  const ResultScreen({
    super.key,
    required this.frontImage,
    required this.latitude,
    required this.longitude,
    required this.registerFaceId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar('Đăng ký khuôn mặt'),
      backgroundColor: const Color(0xFFF6F7F9),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Section
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.check_circle_outline, color: Color(0xFF4CAF50), size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Xác nhận ảnh chụp',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF212121)),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vui lòng kiểm tra kỹ ảnh trước khi đăng ký',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Image Preview with Card Style
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(frontImage, fit: BoxFit.cover),
                ),
              ),
            ),
          ),

          // Info Section
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              children: [
                _buildInfoRow(
                  Icons.location_on,
                  'Vị trí',
                  '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}',
                ),
                const Divider(height: 20),
                _buildInfoRow(Icons.access_time, 'Thời gian', DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())),
              ],
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: const BorderSide(color: Color(0xFF2196F3)),
                    ),
                    child: const Text(
                      'Chụp lại',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF2196F3)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ButtonWidget(
                    onPress: () {
                      registerFaceId(frontImage);
                    },
                    title: 'Xác nhận đăng ký',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFF2196F3).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF2196F3), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF212121))),
            ],
          ),
        ),
      ],
    );
  }
}
