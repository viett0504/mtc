import 'package:base_getx/core/mixins/allow_screenshot_mixin.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/presentation/pdf_view_trainning/pdf_viewer_controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PDFViewerPage extends StatefulWidget {
  final Lesson lesson;
  final int channelId;

  const PDFViewerPage({super.key, required this.lesson, required this.channelId});

  @override
  State<PDFViewerPage> createState() => _PDFViewerPageState();
}

class _PDFViewerPageState extends State<PDFViewerPage> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  late final PdfViewerTrainingController _controller;
  bool _pdfFailed = false;

  @override
  void initState() {
    _controller = Get.put(PdfViewerTrainingController());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        widget.lesson.name ?? "Nội dung đào tạo",
        actions: [
          IconButton(
            icon: const Icon(
              Icons.bookmark,
              color: Colors.white,
              semanticLabel: 'Bookmark',
            ),
            onPressed: () {
              _pdfViewerKey.currentState?.openBookmarkView();
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationWidget(
        title: 'Làm bài thi',
        onPress: () {
          _controller.goToPage(widget.channelId, widget.lesson.id ?? 0, true);
        },
      ),
      body: widget.lesson.websiteUrl != null && !_pdfFailed
          ? SfPdfViewer.network(
              "${widget.lesson.websiteUrl}/pdf_content",
              key: _pdfViewerKey,

              // Nếu tải PDF thất bại (404, 500, timeout, v.v.)
              onDocumentLoadFailed: (details) {
                setState(() {
                  _pdfFailed = true;
                });
              },
            )
          : const Center(
              child: Text(
                "Chưa có nội dung.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
    );
  }
}
