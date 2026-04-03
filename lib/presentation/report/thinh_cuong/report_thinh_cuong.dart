import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ReportThinhCuong extends StatefulWidget {
  const ReportThinhCuong({super.key});

  @override
  State<ReportThinhCuong> createState() => _ReportThinhCuongState();
}

class _ReportThinhCuongState extends State<ReportThinhCuong> {
  WebViewController? _controller;

  @override
  void initState() {
    super.initState();

    // if (Platform.isAndroid) {
    //   WebView.platform = SurfaceAndroidWebView();
    // }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: (WebResourceError error) {},
          // onNavigationRequest: (NavigationRequest request) {
          //   if (request.url.startsWith(
          //       'https://app.powerbi.com/view?r=eyJrIjoiYzc3Yjg5MWMtNmIwYy00OGQ3LWJhMzQtZTQ1YmU4OTMxNzRkIiwidCI6ImRmMmQyNGM0LTVlYTAtNDFjZi05ZjVhLTNmODFiYjBjNTZiNSIsImMiOjEwfQ%3D%3D')) {
          //     return NavigationDecision.prevent;
          //   }
          //   return NavigationDecision.navigate;
          // },
        ),
      )
      ..loadRequest(Uri.parse(
          'https://app.powerbi.com/view?r=eyJrIjoiYzc3Yjg5MWMtNmIwYy00OGQ3LWJhMzQtZTQ1YmU4OTMxNzRkIiwidCI6ImRmMmQyNGM0LTVlYTAtNDFjZi05ZjVhLTNmODFiYjBjNTZiNSIsImMiOjEwfQ%3D%3D'));

    // _controller = WebViewController()
    //   ..loadRequest(Uri.parse(
    //       'https://app.powerbi.com/view?r=eyJrIjoiYzc3Yjg5MWMtNmIwYy00OGQ3LWJhMzQtZTQ1YmU4OTMxNzRkIiwidCI6ImRmMmQyNGM0LTVlYTAtNDFjZi05ZjVhLTNmODFiYjBjNTZiNSIsImMiOjEwfQ%3D%3D'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar('Báo cáo Thịnh Cường'),
      body: _controller == null
          ? const Center(child: CircularProgressIndicator())
          : WebViewWidget(
              controller: _controller!,
            ),
    );
  }
}
