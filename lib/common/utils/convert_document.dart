import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

Future<void> shareBase64File({
  required String base64Str,
  required String fileName,
  required String fileExtension,
}) async {
  try {
    final bytes = base64Decode(base64Str);
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/$fileName$fileExtension';
    final file = File(filePath);

    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(filePath)],
      text: 'Chia sẻ file: $fileName',
    );

    // EasyLoading.showToast('Lưu thành công');
  } catch (e) {
    EasyLoading.showToast('Không thể chia sẻ file', toastPosition: EasyLoadingToastPosition.center);
  }
}
