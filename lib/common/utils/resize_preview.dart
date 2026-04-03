import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

Future<File> resizeAndSaveImage(File inputFile) async {
  final bytes = await inputFile.readAsBytes();
  final original = img.decodeImage(bytes)!;
  final resized = img.copyResize(original, width: 224, height: 224);

  final jpg = img.encodeJpg(resized);
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/resized_preview.jpg');
  await file.writeAsBytes(jpg);

  return file;
}
