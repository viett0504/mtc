import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class Attachment {
  final int? id;
  final String? name;
  final String? mimetype;
  final String? datas;
  final String? url;

  Attachment({
    this.id,
    this.name,
    this.mimetype,
    this.datas,
    this.url,
  });

  /// Parse từ JSON sang model (check null đầy đủ)
  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] is int ? json['id'] : (json['id'] != null ? int.tryParse(json['id'].toString()) : null),
      name: json['name'] as String?,
      mimetype: json['mimetype'] as String?,
      datas: json['datas'] as String?,
      url: json['url'] as String?,
    );
  }

  /// Convert ngược từ model sang JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mimetype': mimetype,
      'datas': datas,
      'url': url,
    };
  }

  /// Tính kích thước file base64 (đơn vị byte)
  int get fileSizeInBytes {
    try {
      if (datas == null) return 0;
      final decodedBytes = base64Decode(datas!);
      return decodedBytes.length;
    } catch (_) {
      return 0;
    }
  }

  /// Tạo file tạm từ base64 (trả về path hoặc null nếu lỗi)
  Future<String?> getTempFilePath() async {
    try {
      if (datas == null || name == null) return null;
      final decodedBytes = base64Decode(datas!);
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/$name';
      final file = File(filePath);
      await file.writeAsBytes(decodedBytes);
      return file.path;
    } catch (e) {
      print('Lỗi tạo file từ base64: $e');
      return null;
    }
  }

  /// Lấy đuôi file (ví dụ: ".pdf")
  String? get fileExtension {
    if (name == null) return null;
    final parts = name!.split('.');
    return parts.length > 1 ? '.${parts.last}' : null;
  }
}
