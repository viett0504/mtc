// lib/common/logger/api_logger.dart

import 'dart:convert';
import 'package:dio/dio.dart';

class ApiLogger {
  static final List<ApiLogEntry> _logs = [];

  static void addLog({
    required RequestOptions request,
    Response? response,
    DioException? error,
  }) {
    _logs.add(ApiLogEntry(
      method: request.method,
      url: request.uri.toString(),
      headers: request.headers,
      requestBody: request.data,
      responseBody: response?.data,
      statusCode: response?.statusCode ?? error?.response?.statusCode,
      timestamp: DateTime.now(),
    ));
  }

  static List<ApiLogEntry> get logs => List.unmodifiable(_logs);

  static void clearLogs() {
    _logs.clear();
  }
}

class ApiLogEntry {
  final String method;
  final String url;
  final dynamic requestBody;
  final Map<String, dynamic> headers;
  final dynamic responseBody;
  final int? statusCode;
  final DateTime timestamp;

  ApiLogEntry({
    required this.method,
    required this.url,
    required this.requestBody,
    required this.headers,
    required this.responseBody,
    required this.statusCode,
    required this.timestamp,
  });

  String get curl {
    final buffer = StringBuffer();
    buffer.write("curl -X $method '$url'");

    headers.forEach((key, value) {
      buffer.write(" \\\n  --header '$key: $value'");
    });

    if (requestBody != null && requestBody.toString().isNotEmpty) {
      try {
        final jsonBody = (requestBody is String) ? requestBody : jsonEncode(requestBody);
        buffer.write(" \\\n  --data-raw '$jsonBody'");
      } catch (_) {
        buffer.write(" \\\n  --data-raw '<Non-JSON body>'");
      }
    }

    return buffer.toString();
  }

  String get requestFormatted {
    try {
      return const JsonEncoder.withIndent('  ').convert(requestBody);
    } catch (_) {
      return requestBody?.toString() ?? '';
    }
  }

  String get responseFormatted {
    try {
      return const JsonEncoder.withIndent('  ').convert(responseBody);
    } catch (_) {
      return responseBody?.toString() ?? '';
    }
  }
}
