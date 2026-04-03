import 'dart:convert';
import 'dart:io';
import 'package:base_getx/config/update_app/models/remote_dialog_config.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Kiểm tra Remote Config để tìm thông báo và hiển thị Dialog
Future<void> checkRemoteConfigDialog(BuildContext context) async {
  try {
    final remoteConfig = FirebaseRemoteConfig.instance;

    // Cấu hình Remote Config
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero, // Đổi thành Duration(hours: 1) cho production
      ),
    );

    // Fetch và activate
    await remoteConfig.fetchAndActivate();

    // Lấy platform
    final platform = Platform.isAndroid ? 'android' : 'ios';

    // Lấy thông tin chuỗi JSON từ Remote Config
    final String dialogConfigString = remoteConfig.getString('show_dialog_$platform');

    // Nếu không có config hoặc chuỗi rỗng, không làm gì cả
    if (dialogConfigString.isEmpty) {
      //   debugPrint('Remote Config: Không tìm thấy config cho "show_dialog_$platform"');
      return;
    }

    // debugPrint("dialogConfigString: $dialogConfigString");

    // Phân tích chuỗi JSON thành RemoteDialogConfig
    final dynamic dialogData = jsonDecode(dialogConfigString);
    if (dialogData is! Map<String, dynamic>) return;

    final config = RemoteDialogConfig.fromJson(dialogData);

    // Kiểm tra điều kiện hiển thị
    if (!_shouldShowDialog(config, platform)) {
      //   debugPrint('Remote Config: Dialog không thỏa điều kiện hiển thị');
      return;
    }

    // Kiểm tra context còn tồn tại không
    if (!context.mounted) return;

    // Hiển thị dialog
    await _showConfigDialog(context, config);
  } catch (e) {
    // debugPrint('Lỗi khi kiểm tra Remote Config: $e');
  }
}

/// Kiểm tra các điều kiện để hiển thị dialog
bool _shouldShowDialog(RemoteDialogConfig config, String platform) {
  // Kiểm tra is_show
  if (!config.isShow) return false;

  // Kiểm tra platform
  if (!config.platform.contains(platform)) return false;

  return true;
}

/// Hiển thị dialog dựa trên config với UI/UX đẹp hơn
Future<void> _showConfigDialog(BuildContext context, RemoteDialogConfig config) async {
  // Kiểm tra có image không
  final hasImage = config.imageUrl != null && config.imageUrl!.isNotEmpty;

  return showDialog(
    context: context,
    barrierDismissible: config.canClose,
    builder: (BuildContext ctx) {
      return PopScope(
        canPop: config.canClose,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasImage)
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: Image.network(
                        config.imageUrl!,
                        fit: BoxFit.cover,
                        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                          if (wasSynchronouslyLoaded) return child;
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: frame != null
                                ? child
                                : Container(
                                    color: Colors.grey[200],
                                    child: Center(
                                      child: SizedBox(
                                        width: 32,
                                        height: 32,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 3,
                                          color: Colors.grey[400],
                                        ),
                                      ),
                                    ),
                                  ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.image_not_supported,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        config.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        config.message,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _buildDialogActions(ctx, config),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildDialogActions(BuildContext context, RemoteDialogConfig config) {
  final hasSecondary = config.secondaryButtonText != null;

  if (hasSecondary) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => _handleAction(
              context,
              config.actions?.secondary,
              config.extra?.trackingId,
              'secondary',
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              side: BorderSide(color: Colors.grey[300]!),
            ),
            child: Text(
              config.secondaryButtonText!,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _handleAction(
              context,
              config.actions?.primary,
              config.extra?.trackingId,
              'primary',
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: Text(
              config.buttonText ?? 'OK',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  } else {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _handleAction(
          context,
          config.actions?.primary,
          config.extra?.trackingId,
          'primary',
        ),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        child: Text(
          config.buttonText ?? 'OK',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

Future<void> _handleAction(
  BuildContext context,
  DialogActionItem? action,
  String? trackingId,
  String buttonType,
) async {
  if (trackingId != null) {}
  if (action == null) {
    Navigator.of(context).pop();
    return;
  }

  switch (action.type) {
    case 'url':
      if (action.value != null && action.value!.isNotEmpty) {
        try {
          final uri = Uri.parse(action.value!);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            debugPrint('Không thể mở URL: ${action.value}');
          }
        } catch (e) {
          debugPrint('Lỗi khi mở URL: $e');
        }
      }
      Navigator.of(context).pop();
      break;

    case 'dismiss':
      Navigator.of(context).pop();
      break;

    case 'deep_link':
      if (action.value != null && action.value!.isNotEmpty) {
        debugPrint('Deep link: ${action.value}');
      }
      Navigator.of(context).pop();
      break;

    default:
      Navigator.of(context).pop();
  }
}
