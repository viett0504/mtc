import 'dart:convert';
import 'dart:io';

/// Model để lưu thông tin ảnh tài sản
class AssetImageModel {
  final String name;
  final String datas; // Base64 encoded string
  final String mimetype;
  final File? file; // File gốc để hiển thị preview

  AssetImageModel({
    required this.name,
    required this.datas,
    required this.mimetype,
    this.file,
  });

  /// Tạo AssetImageModel từ File
  static Future<AssetImageModel> fromFile(File file) async {
    final bytes = await file.readAsBytes();
    final base64String = base64Encode(bytes);
    final fileName = file.path.split('/').last;

    // Xác định mimetype dựa trên extension
    String mimetype = 'image/jpeg';
    if (fileName.toLowerCase().endsWith('.png')) {
      mimetype = 'image/png';
    } else if (fileName.toLowerCase().endsWith('.jpg') || fileName.toLowerCase().endsWith('.jpeg')) {
      mimetype = 'image/jpeg';
    }

    return AssetImageModel(
      name: fileName,
      datas: base64String,
      mimetype: mimetype,
      file: file,
    );
  }

  /// Chuyển đổi sang Map để gửi API
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'datas': datas,
      'mimetype': mimetype,
    };
  }

  /// Tạo từ JSON
  factory AssetImageModel.fromJson(Map<String, dynamic> json) {
    return AssetImageModel(
      name: json['name'] as String,
      datas: json['datas'] as String,
      mimetype: json['mimetype'] as String,
    );
  }
}
