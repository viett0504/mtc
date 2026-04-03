import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PowerBIService {
  final BuildContext context;

  PowerBIService(this.context);

  Future<void> openPowerBIWithCheck() async {
    const reportUrl =
        'https://app.powerbi.com/groups/me/reports/35b96da2-85ad-4aa1-8f91-854aaccc6a43/c08328a5aa577a1d91e3?experience=power-bi';
    const reportId = '35b96da2-85ad-4aa1-8f91-854aaccc6a43';
    const groupId = '6545a75f-fdf3-4651-ac26-b0d7b814b171';
    const pageId = 'c08328a5aa577a1d91e3';

    final List<Uri> appLinks = [
      Uri.parse('mspbi://reports/$reportId?page=$pageId&group=$groupId'),
      Uri.parse('mspbi://app/OpenReport?reportId=$reportId&groupId=$groupId&pageId=$pageId'),
      Uri.parse('mspbi://reports/$reportId'),
      Uri.parse('https://app.powerbi.com/groups/$groupId/reports/$reportId/ReportSection$pageId'),
    ];

    final Uri webReportUri = Uri.parse(reportUrl);
    final Uri appStoreUri = Uri.parse('https://apps.apple.com/us/app/microsoft-power-bi/id929738808');
    final Uri playStoreUri = Uri.parse('https://play.google.com/store/apps/details?id=com.microsoft.powerbim');

    bool appOpenedSuccessfully = await _tryOpenApp(appLinks);

    if (!appOpenedSuccessfully) {
      final shouldInstall = await _askUserToInstallApp();

      if (shouldInstall) {
        await _redirectToStore(appStoreUri, playStoreUri);
      } else {
        await launchUrl(webReportUri, mode: LaunchMode.externalApplication);
      }
    }
  }

  Future<bool> _tryOpenApp(List<Uri> appLinks) async {
    for (Uri appLink in appLinks) {
      try {
        final bool launched = await launchUrl(
          appLink,
          mode: LaunchMode.externalApplication,
        );

        if (launched) {
          return true;
        } else {}
      } catch (e) {
        debugPrint('Lỗi khi thử mở app link: $appLink - $e');
        continue;
      }
    }

    return false;
  }

  Future<bool> _askUserToInstallApp() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false, // Không cho phép đóng bằng cách tap ra ngoài
          builder: (ctx) => AlertDialog(
            title: const Text(
              "Power BI chưa được cài đặt",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Để có trải nghiệm tốt nhất, bạn nên cài đặt ứng dụng Power BI."),
                SizedBox(height: 8),
                Text(
                  "Bạn có muốn:",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            actions: [
              TextButton.icon(
                icon: const Icon(Icons.web, size: 18),
                label: const Text("Mở trên web"),
                onPressed: () => Navigator.of(ctx).pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey[600],
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.download, size: 18),
                label: const Text("Tải ứng dụng"),
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _redirectToStore(Uri appStoreUri, Uri playStoreUri) async {
    try {
      bool storeOpened = false;

      if (Platform.isIOS) {
        final List<String> iosLinks = [
          'itms-apps://apps.apple.com/app/id929738808',
          appStoreUri.toString(),
        ];

        for (String link in iosLinks) {
          try {
            storeOpened = await launchUrl(
              Uri.parse(link),
              mode: LaunchMode.externalApplication,
            );
            if (storeOpened) {
              break;
            }
          } catch (e) {
            debugPrint('Lỗi với iOS link $link: $e');
          }
        }
      } else if (Platform.isAndroid) {
        final List<String> androidLinks = [
          'market://details?id=com.microsoft.powerbim',
          playStoreUri.toString(),
        ];

        for (String link in androidLinks) {
          try {
            storeOpened = await launchUrl(
              Uri.parse(link),
              mode: LaunchMode.externalApplication,
            );
            if (storeOpened) {
              break;
            }
          } catch (e) {
            debugPrint('Lỗi với Android link $link: $e');
          }
        }
      }

      if (!storeOpened) {
        _showStoreError();
      }
    } catch (e) {
      debugPrint('Lỗi chung khi mở store: $e');
      _showStoreError();
    }
  }

  /// Hiển thị lỗi khi không mở được store
  void _showStoreError() {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text('Không thể mở cửa hàng ứng dụng. Vui lòng tự tìm và cài đặt Power BI.'),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
          ),
        ),
      );
    }
  }
}
