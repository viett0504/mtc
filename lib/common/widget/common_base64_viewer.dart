import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';

class CommonBase64Viewer extends StatelessWidget {
  final String filePath;
  final String fileName;

  const CommonBase64Viewer({
    super.key,
    required this.filePath,
    required this.fileName,
  });

  bool get isPdf => fileName.toLowerCase().endsWith('.pdf');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar('Xem file'),
      body: isPdf
          ? PDFView(
              filePath: filePath,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
            )
          : FutureBuilder<Uint8List>(
              future: File(filePath).readAsBytes(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Không thể tải ảnh'));
                } else {
                  return InteractiveViewer(
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Image.memory(
                          snapshot.data!,
                          fit: BoxFit.fitHeight,
                          width: MediaQuery.of(context).size.width,
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
    );
  }
}
