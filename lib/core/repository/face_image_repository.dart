import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/image_face/face_response.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class FaceImageRepository {
  static FaceImageRepository get call => Injection.locator<FaceImageRepository>();
  Future<FaceRegistrationResponse?> faceImage() async {
    final response = await ApiService.call().faceImage();
    return response;
  }
}
