import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/models/success/success.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class SlideRepository {
  static SlideRepository get call => Injection.locator<SlideRepository>();

  Future<ListData<SlideChannel>> getListSlide() async {
    const query = "{id, name, user_id{id, name}, members_count, write_date}";
    const filter = '[["is_published","=",true]]';
    return ApiService.call().getListSlide(query, filter);
  }

  Future<Success<List<CourseDetail>>> getListCourse() async {
    return ApiService.call().getListCourse();
  }

  Future<Success<CourseDetail>> getCourseDetail(int id) async {
    return ApiService.call().getCourseDetail(id);
  }

  Future<Success<dynamic>> joinCourse(int id) async {
    return ApiService.call().joinCourse(id);
  }

  //cập nật thười gian chạy video
  Future<Success<dynamic>> updateProgressVideo(
    int id,
    Map<String, dynamic> json,
  ) async {
    return ApiService.call().updateTimeVideo(id, json);
  }

  Future<Success<ListQuiz>> getListQuiz(int id) async {
    return ApiService.call().getListQuiz(id);
  }

  Future<Success<ListQuiz>> getLessonQuiz(int id) async {
    return ApiService.call().getLessonQuiz(id);
  }

  Future<Success<ListQuiz>> getLessonQuizRandom(int id) async {
    return ApiService.call().getLessonQuizRandom(id);
  }

  Future<Success<LessonDetail>> getLessonDetail(int id) async {
    return ApiService.call().getLessonDetail(id);
  }

  Future<ResponseData<Success<dynamic>>> submitQuiz({
    required int channelId,
    required int slideId,
    required List<int> answer,
  }) async {
    final params = <String, dynamic>{
      "channel_id": channelId,
      "answer_ids": answer,
    };

// 👇 Kiểm tra và chỉ thêm slide_id nếu hợp lệ
    if (slideId != 0 && slideId != -1) {
      params["slide_id"] = slideId;
    }

    final body = {
      "id": 2,
      "jsonrpc": "2.0",
      "method": "call",
      "params": params,
    };
    return ApiService.call().submitQuiz(body);
  }
}
