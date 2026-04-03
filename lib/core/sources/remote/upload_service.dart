import 'dart:convert';
import 'dart:io';
import 'package:base_getx/core/models/location/attendance_location.dart';
import 'package:dio/dio.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/response_data/base_response.dart';
import 'package:base_getx/core/models/user/face_recognition_result.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/config/network/dio_manager.dart';

class UploadService {
  final Dio _dio;

  UploadService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                connectTimeout: const Duration(milliseconds: 2 * 60 * 1000),
                receiveTimeout: const Duration(seconds: 2 * 60 * 1000),
                validateStatus: (status) => status != null && status < 500,
              ),
            ) {
    _dio.interceptors.add(LoggingInterceptor());
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = UserRepository.call.accessToken;
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  /// Upload ảnh khuôn mặt để đăng ký
  Future<BaseResponse<dynamic>> uploadFace(File file) async {
    try {
      if (!await file.exists()) {
        return BaseResponse<dynamic>(
          code: 400,
          message: 'File không tồn tại',
          data: null,
        );
      }

      final fileSize = await file.length();
      if (fileSize > 10 * 1024 * 1024) {
        return BaseResponse<dynamic>(
          code: 413,
          message: 'File quá lớn (tối đa 10MB)',
          data: null,
        );
      }

      final formData = FormData.fromMap({
        'files': [
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        ],
      });

      final response = await _dio.post(
        '/face_recognize/api/register',
        data: formData,
      );

      return _parseResponse(response.data);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Chấm công bằng khuôn mặt
  Future<BaseResponse<FaceRecognitionResult>> checkIn(
    File file,
    double lat,
    double long,
  ) async {
    try {
      if (!await file.exists()) {
        return BaseResponse<FaceRecognitionResult>(
          code: 400,
          message: 'File không tồn tại',
          data: null,
        );
      }

      if (lat < -90 || lat > 90 || long < -180 || long > 180) {
        return BaseResponse<FaceRecognitionResult>(
          code: 400,
          message: 'Tọa độ không hợp lệ',
          data: null,
        );
      }

      final formData = FormData.fromMap({
        'files': [
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        ],
        'lat': lat,
        'long': long,
      });

      final response = await _dio.post(
        '/face_recognize/api/recognize',
        data: formData,
        options: Options(validateStatus: (_) => true),
      );

      return _parseCheckInResponse(response);
    } catch (e) {
      return _handleCheckInError(e);
    }
  }

  /// Lấy danh sách địa điểm chấm công
  Future<List<AttendanceLocation>> getAttendanceLocations() async {
    try {
      final response = await _dio.get(
        '/api/hr.attendance.location',
        queryParameters: {
          'query': '{id, name, lat, long, epsilon}',
        },
      );

      if (response.statusCode != 200) return [];

      final data = response.data;
      dynamic jsonData = data is String ? jsonDecode(data) : data;

      if (jsonData is Map<String, dynamic>) {
        final List list = jsonData['result'] ?? [];
        return list.map((e) => AttendanceLocation.fromJson(e as Map<String, dynamic>)).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Parse response chung
  BaseResponse<dynamic> _parseResponse(dynamic data) {
    try {
      dynamic jsonData = data is String ? jsonDecode(data) : data;

      if (jsonData is Map<String, dynamic>) {
        return BaseResponse<dynamic>.fromJson(jsonData, (json) => json);
      }

      return BaseResponse<dynamic>(
        code: 500,
        message: 'Response không đúng định dạng',
        data: null,
      );
    } catch (e) {
      return BaseResponse<dynamic>(
        code: 500,
        message: 'Lỗi parse response',
        data: null,
      );
    }
  }

  /// Parse response checkIn
  BaseResponse<FaceRecognitionResult> _parseCheckInResponse(Response response) {
    final statusCode = response.statusCode ?? 0;

    // Xử lý các HTTP status codes
    if (statusCode == 0) {
      return BaseResponse<FaceRecognitionResult>(
        code: 0,
        message: 'Không nhận được phản hồi từ server',
        data: null,
      );
    }

    if (statusCode == 401) {
      return BaseResponse<FaceRecognitionResult>(
        code: 401,
        message: 'Phiên đăng nhập hết hạn',
        data: null,
      );
    }

    if (statusCode == 403) {
      return BaseResponse<FaceRecognitionResult>(
        code: 403,
        message: 'Không có quyền truy cập',
        data: null,
      );
    }

    if (statusCode == 404) {
      return BaseResponse<FaceRecognitionResult>(
        code: 404,
        message: 'Không tìm thấy API',
        data: null,
      );
    }

    if (statusCode >= 500) {
      return BaseResponse<FaceRecognitionResult>(
        code: statusCode,
        message: 'Lỗi máy chủ',
        data: null,
      );
    }

    // Parse data
    try {
      dynamic data = response.data;
      data = data is String ? jsonDecode(data) : data;

      if (data is! Map<String, dynamic>) {
        return BaseResponse<FaceRecognitionResult>(
          code: 500,
          message: 'Response không đúng định dạng',
          data: null,
        );
      }

      return BaseResponse<FaceRecognitionResult>.fromJson(
        data,
        (json) {
          if (json == null) throw const FormatException('JSON data is null');
          return FaceRecognitionResult.fromJson(json as Map<String, dynamic>);
        },
      );
    } catch (e) {
      return BaseResponse<FaceRecognitionResult>(
        code: 500,
        message: 'Lỗi parse dữ liệu',
        data: null,
      );
    }
  }

  /// Xử lý error chung
  BaseResponse<dynamic> _handleError(dynamic error) {
    if (error is DioException) {
      return _handleDioError<dynamic>(error);
    }

    if (error is SocketException) {
      return BaseResponse<dynamic>(
        code: 0,
        message: 'Không có kết nối Internet',
        data: null,
      );
    }

    return BaseResponse<dynamic>(
      code: 500,
      message: 'Lỗi không xác định',
      data: null,
    );
  }

  /// Xử lý error checkIn
  BaseResponse<FaceRecognitionResult> _handleCheckInError(dynamic error) {
    if (error is DioException) {
      return _handleDioError<FaceRecognitionResult>(error);
    }

    if (error is SocketException) {
      return BaseResponse<FaceRecognitionResult>(
        code: 0,
        message: 'Không có kết nối Internet',
        data: null,
      );
    }

    return BaseResponse<FaceRecognitionResult>(
      code: 500,
      message: 'Lỗi không xác định',
      data: null,
    );
  }

  /// Xử lý DioException chung (generic)
  BaseResponse<T> _handleDioError<T>(DioException e) {
    // Timeout errors
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return BaseResponse<T>(
        code: 408,
        message: 'Hết thời gian kết nối',
        data: null,
      );
    }

    // Connection error
    if (e.type == DioExceptionType.connectionError) {
      return BaseResponse<T>(
        code: 0,
        message: 'Không có kết nối Internet',
        data: null,
      );
    }

    // Request cancelled
    if (e.type == DioExceptionType.cancel) {
      return BaseResponse<T>(
        code: 499,
        message: 'Yêu cầu bị hủy',
        data: null,
      );
    }

    // Bad response - try to parse error message from server
    if (e.response?.data != null) {
      try {
        dynamic data = e.response!.data;
        data = data is String ? jsonDecode(data) : data;

        if (data is Map<String, dynamic>) {
          if (T == FaceRecognitionResult) {
            return BaseResponse<T>.fromJson(
              data,
              (json) {
                if (json == null) throw const FormatException('JSON data is null');
                return FaceRecognitionResult.fromJson(json as Map<String, dynamic>) as T;
              },
            );
          } else {
            return BaseResponse<T>.fromJson(data, (json) => json as T);
          }
        }
      } catch (_) {}
    }

    // Status code errors
    final statusCode = e.response?.statusCode ?? 500;
    final message = _getErrorMessage(statusCode);

    return BaseResponse<T>(
      code: statusCode,
      message: message,
      data: null,
    );
  }

  /// Lấy error message từ status code
  String _getErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Dữ liệu không hợp lệ';
      case 401:
        return 'Phiên đăng nhập hết hạn';
      case 403:
        return 'Không có quyền truy cập';
      case 404:
        return 'Không tìm thấy khuôn mặt trong hệ thống';
      case 413:
        return 'File quá lớn';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'Lỗi máy chủ';
      default:
        return 'Lỗi không xác định';
    }
  }
}
