import 'dart:convert';

import 'package:base_getx/common/utils/app_handler.dart';
import 'package:base_getx/common/widget/error_popup.dart';
import 'package:base_getx/config/router/app_navigator.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/modules/logs/api_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

/// Class quản lý Dio instance và cấu hình interceptors
class DioManager {
  /// Tạo và trả về Dio instance đã được cấu hình
  ///
  /// [showDefaultError] - Có hiển thị lỗi mặc định hay không
  /// [dismissLoading] - Có tự động dismiss loading hay không
  static Dio getDio({
    required bool showDefaultError,
    bool dismissLoading = true,
  }) {
    // Cấu hình base options cho Dio
    final options = BaseOptions(
      baseUrl: AppConstants.baseUrl,
      headers: getAuthorizationHeader(),
      connectTimeout: const Duration(milliseconds: 2 * 60 * 1000), // 2 phút
      receiveTimeout: const Duration(seconds: 2 * 60 * 1000), // 2 phút
    );

    final dio = Dio(options);

    // Thêm các interceptors
    dio.interceptors.addAll([
      // Chỉ log khi đang ở chế độ debug
      if (kDebugMode) LoggingInterceptor(),
      // Xử lý lỗi cho tất cả request
      ErrorHandleInterceptor(showDefaultError, dismissLoading),
    ]);

    return dio;
  }

  /// Lấy header authorization nếu user đã đăng nhập
  static Map<String, String> getAuthorizationHeader() {
    var headers = <String, String>{};

    if (UserRepository.call.isLogin) {
      headers['authorization'] = 'Bearer ${UserRepository.call.accessToken}';
    }

    return headers;
  }
}

// ============================================================================
// INTERCEPTOR XỬ LÝ LỖI
// ============================================================================

/// Interceptor xử lý lỗi và response từ server
class ErrorHandleInterceptor extends Interceptor {
  final bool showDefaultError; // Có hiển thị thông báo lỗi mặc định không
  final bool dismissLoading; // Có tự động tắt loading không

  const ErrorHandleInterceptor(this.showDefaultError, this.dismissLoading);

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    try {
      // Tắt loading nếu cần
      if (dismissLoading) {
        EasyLoading.dismiss();
      }

      final data = response.data;

      // Chỉ xử lý nếu response là Map
      if (data is Map<String, dynamic>) {
        int? code;
        String? message;

        // Trường hợp 1: Response có key 'error'
        if (data.containsKey('error')) {
          final error = data['error'];
          code = error['code'];
          message = error['data']?['message'] ?? error['message'];
        }
        // Trường hợp 2: Response có key 'code' trực tiếp
        else {
          code = data['code'];
          message = data['message'];
        }
        // Kiểm tra nếu có lỗi (code khác 200)
        if (code != null && code != 200) {
          // Xử lý lỗi 401 - Unauthorized (hết phiên đăng nhập)
          if (code == 401) {
            _handleUnauthorized();
          }
          // Hiển thị thông báo lỗi nếu được yêu cầu
          else if (showDefaultError) {
            EasyLoading.showError(
              'Lỗi $code: $message',
              duration: const Duration(seconds: 1),
            );
          }

          // Reject request để app có thể xử lý tiếp
          return handler.reject(
            DioException(
              requestOptions: response.requestOptions,
              error: '$code - $message',
            ),
          );
        }
      }

      // Response OK - cho phép tiếp tục
      handler.next(response);
    } catch (e) {
      // Xử lý exception không mong muốn
      if (showDefaultError) {
        EasyLoading.showError(
          'Lỗi không xác định: $e',
          duration: const Duration(seconds: 1),
        );
      }

      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          error: e,
        ),
      );
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Tắt loading nếu cần
    if (dismissLoading) {
      EasyLoading.dismiss();
    }

    final statusCode = err.response?.statusCode;

    // Xử lý lỗi 401 (trừ API đăng nhập)
    if (statusCode == 401 && !err.requestOptions.path.contains(AppConstants.authenApi)) {
      _handleUnauthorized();
      return handler.reject(err);
    }

    // Lấy message lỗi từ nhiều nguồn khác nhau
    String message = _extractErrorMessage(err);

    // Hiển thị thông báo lỗi nếu được yêu cầu
    if (showDefaultError && message.isNotEmpty) {
      final ctx = navigatorKey.currentContext;
      if (ctx != null) {
        var errorText = message;
        if (errorText.length > 120) {
          errorText = '${errorText.substring(0, 120)}...';
        }

        showErrorDialog(
          "\n${errorText.toString()}\n",
        );
      }
    }

    handler.next(err);
  }

  /// Trích xuất message lỗi từ response
  String _extractErrorMessage(DioException err) {
    final responseData = err.response?.data;
    final statusCode = err.response?.statusCode;

    // Trường hợp 1: Response là HTML (server trả về error page)
    if (responseData is String && responseData.contains('<!DOCTYPE') ||
        responseData is String && responseData.contains('<html')) {
      return _parseHtmlError(responseData, statusCode);
    }

    // Trường hợp 2: Response là JSON/Map
    if (responseData is Map<String, dynamic>) {
      return responseData["ResponseStatus"]?["Message"] ??
          responseData['message'] ??
          _getDefaultErrorMessage(statusCode);
    }

    // Trường hợp 3: Sử dụng message từ DioException hoặc mặc định
    return err.message ?? _getDefaultErrorMessage(statusCode);
  }

  /// Parse HTML error page để lấy thông báo lỗi
  String _parseHtmlError(String html, int? statusCode) {
    // Tìm text trong thẻ <p> hoặc <h1>
    final pMatch = RegExp(r'<p>(.*?)</p>', dotAll: true).firstMatch(html);
    final h1Match = RegExp(r'<h1>(.*?)</h1>', dotAll: true).firstMatch(html);

    String errorText = '';

    if (pMatch != null) {
      errorText = pMatch.group(1) ?? '';
    } else if (h1Match != null) {
      errorText = h1Match.group(1) ?? '';
    }

    // Loại bỏ HTML entities và trim
    errorText = errorText
        .replaceAll('&#x27;', "'")
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();

    // Nếu không parse được, dùng message mặc định
    if (errorText.isEmpty) {
      return _getDefaultErrorMessage(statusCode);
    }

    return errorText;
  }

  /// Lấy thông báo lỗi mặc định dựa trên status code
  String _getDefaultErrorMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Yêu cầu không hợp lệ';
      case 401:
        return 'Phiên đăng nhập đã hết hạn';
      case 403:
        return 'Không có quyền truy cập';
      case 404:
        return 'Không tìm thấy dữ liệu';
      case 408:
        return 'Quá thời gian chờ';
      case 500:
        return 'Lỗi máy chủ';
      case 502:
        return 'Máy chủ không phản hồi';
      case 503:
        return 'Dịch vụ tạm thời không khả dụng';
      default:
        return 'Đã có lỗi xảy ra';
    }
  }

  /// Xử lý khi user bị unauthorized (hết phiên đăng nhập)
  void _handleUnauthorized() {
    EasyLoading.showInfo('Phiên đăng nhập đã hết hạn');
    UserRepository.call.setLoginState(false);
    AppHandler.handleUnauthorized();
  }
}

// ============================================================================
// INTERCEPTOR LOGGING (CHỈ CHẠY Ở DEBUG MODE)
// ============================================================================

/// Interceptor để log thông tin request/response trong debug mode
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (kDebugMode) {
      debugPrint('\n┌─────────────────────────────────────────────');
      debugPrint('│  REQUEST');
      debugPrint('├─────────────────────────────────────────────');
      debugPrint('│ Method: ${options.method}');
      debugPrint('│ URL: ${options.uri}');
      debugPrint('├─────────────────────────────────────────────');
      debugPrint('│  HEADERS:');

      options.headers.forEach((key, value) {
        debugPrint('│   • $key: $value');
      });

      final data = options.data;
      String? curlData;
      bool isFormData = false;

      // Xử lý FormData (file upload)
      if (data is FormData) {
        isFormData = true;
        debugPrint('├─────────────────────────────────────────────');
        debugPrint('│  FORM DATA:');

        // Log các field text
        for (final field in data.fields) {
          debugPrint('│   • ${field.key}: ${field.value}');
        }

        // Log các file
        for (final file in data.files) {
          final multipart = file.value;
          final length = multipart.length;
          final fileSizeMB = (length / (1024 * 1024)).toStringAsFixed(2);

          debugPrint(
            '│   📎 ${file.key}: ${multipart.filename} ($fileSizeMB MB)',
          );
        }
      }
      // Xử lý JSON data
      else if (data != null) {
        debugPrint('├─────────────────────────────────────────────');
        debugPrint('│ 📝 BODY:');

        try {
          curlData = jsonEncode(data);
          // Pretty print JSON (mỗi dòng thụt vào)
          const decoder = JsonDecoder();
          const encoder = JsonEncoder.withIndent('  ');
          final prettyJson = encoder.convert(decoder.convert(curlData));

          prettyJson.split('\n').forEach((line) {
            debugPrint('│   $line');
          });
        } catch (_) {
          debugPrint('│   <Non-JSON body>');
        }
      }

      // Tạo CURL command để test bằng command line
      debugPrint('├─────────────────────────────────────────────');
      debugPrint('│ 🔧 CURL COMMAND:');
      final curlCommand = _generateCurlCommand(
        options,
        isFormData: isFormData,
        curlData: curlData,
      );
      curlCommand.split('\n').forEach((line) {
        debugPrint('│ $line');
      });

      debugPrint('└─────────────────────────────────────────────\n');
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('\n┌─────────────────────────────────────────────');
      debugPrint('│ RESPONSE');
      debugPrint('├─────────────────────────────────────────────');
      debugPrint('│ Status Code: ${response.statusCode}');
      debugPrint('│ URL: ${response.requestOptions.uri}');
      debugPrint('├─────────────────────────────────────────────');
      debugPrint('│  DATA:');

      // Pretty print response JSON
      //   try {
      //     const encoder = JsonEncoder.withIndent('  ');
      //     // final prettyJson = encoder.convert(response.data);
      //     // prettyJson.split('\n').forEach((line) {
      //     //   debugPrint('│   $line');
      //     // });
      //   } catch (_) {
      //     debugPrint('│   ${response.data}');
      //   }

      debugPrint('└─────────────────────────────────────────────\n');
    }

    // Lưu log vào hệ thống (optional)
    ApiLogger.addLog(request: response.requestOptions, response: response);

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('\n┌─────────────────────────────────────────────');
      debugPrint('│  ERROR');
      debugPrint('├─────────────────────────────────────────────');
      debugPrint('│ Status Code: ${err.response?.statusCode ?? "N/A"}');
      debugPrint('│ URL: ${err.requestOptions.uri}');
      debugPrint('│ Error Type: ${err.type}');
      debugPrint('├─────────────────────────────────────────────');
      debugPrint('│ MESSAGE:');
      debugPrint('│   ${err.message ?? "No message"}');

      // Log response data nếu có
      if (err.response != null) {
        debugPrint('├─────────────────────────────────────────────');
        debugPrint('│  ERROR RESPONSE:');

        // try {
        // //   const encoder = JsonEncoder.withIndent('  ');
        // //   final prettyJson = encoder.convert(err.response?.data);
        // //   prettyJson.split('\n').forEach((line) {
        // //     debugPrint('│   $line');
        // //   });
        // } catch (_) {
        //   debugPrint('│   ${err.response?.data}');
        // }
      }

      debugPrint('└─────────────────────────────────────────────\n');
    }

    // Lưu log vào hệ thống (optional)
    ApiLogger.addLog(request: err.requestOptions, error: err);

    handler.next(err);
  }

  /// Tạo CURL command để test API bằng terminal
  String _generateCurlCommand(
    RequestOptions options, {
    required bool isFormData,
    String? curlData,
  }) {
    final method = options.method.toUpperCase();
    final uri = options.uri;
    final headers = options.headers;

    final buffer = StringBuffer();
    buffer.write("curl -X $method '${uri.toString()}' \\");

    // Thêm headers
    headers.forEach((key, value) {
      buffer.write("\n  -H '$key: $value' \\");
    });

    // Thêm body data
    if (isFormData && options.data is FormData) {
      final formData = options.data as FormData;

      // Thêm các field
      for (final field in formData.fields) {
        buffer.write("\n  -F '${field.key}=${field.value}' \\");
      }

      // Thêm các file
      for (final file in formData.files) {
        final multipart = file.value;
        buffer.write("\n  -F '${file.key}=@${multipart.filename}' \\");
      }
    } else if (curlData != null) {
      buffer.write("\n  --data-raw '$curlData'");
    }

    return buffer.toString();
  }
}
