import 'dart:io';

import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/location/attendance_location.dart';
import 'package:base_getx/core/models/response_data/base_response.dart';
import 'package:base_getx/core/models/user/face_recognition_result.dart';
import 'package:base_getx/core/sources/remote/upload_service.dart';
import 'package:dio/dio.dart';

class FaceRepository {
  static FaceRepository get call => Injection.locator<FaceRepository>();
  final uploadService = UploadService();

  Future<BaseResponse<FaceRecognitionResult>?> checkIn(
    File imageFile,
    double lat,
    double long,
  ) async {
    try {
      final response = await uploadService.checkIn(imageFile, lat, long);
      //   final response = await uploadService.checkIn(imageFile, 20.9999509, 105.7890952);
      return response;
    } on DioException catch (e) {
      BaseResponse<Map<String, dynamic>>.fromJson(
        e.response?.data as Map<String, dynamic>,
        (json) => json as Map<String, dynamic>,
      );

      return null;
    }
  }

  Future<BaseResponse> registerFace(File imageFile) async {
    try {
      await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
      );
      final response = await uploadService.uploadFace(imageFile);
      return response;
    } on DioException catch (e) {
      final data = BaseResponse<Map<String, dynamic>>.fromJson(
        e.response?.data as Map<String, dynamic>,
        (json) => json as Map<String, dynamic>,
      );

      return data;
    }
  }

  Future<List<AttendanceLocation>> getAttendanceLocations() async {
    final response = await uploadService.getAttendanceLocations();
    return response;
  }
}
