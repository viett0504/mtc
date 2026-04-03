import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/models/success/success.dart';
import 'package:base_getx/core/repository/slide_repo.dart';
import 'package:base_getx/presentation/exam/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ─── Fake SlideRepository ─────────────────────────────────────────────────────

class FakeSlideRepository extends Fake implements SlideRepository {
  // Result to return from submitQuiz
  ResponseData<Success<dynamic>>? submitResult;
  Exception? submitException;

  // Call tracking
  int? lastChannelId;
  int? lastSlideId;
  List<int>? lastAnswer;

  @override
  Future<ResponseData<Success<dynamic>>> submitQuiz({
    required int channelId,
    required int slideId,
    required List<int> answer,
  }) async {
    lastChannelId = channelId;
    lastSlideId = slideId;
    lastAnswer = answer;

    if (submitException != null) throw submitException!;
    return submitResult ?? _successResponse();
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

/// Tạo response thành công (success: true)
ResponseData<Success<dynamic>> _successResponse({String? message}) =>
    ResponseData(
      Success<dynamic>(success: true, message: message),
    );

/// Tạo response thất bại (success: false)
ResponseData<Success<dynamic>> _failResponse({String? message}) =>
    ResponseData(
      Success<dynamic>(success: false, message: message ?? 'Lỗi không xác định'),
    );

// ─── Main ─────────────────────────────────────────────────────────────────────

void main() {
  late ExamController controller;
  late FakeSlideRepository fakeRepo;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;

    fakeRepo = FakeSlideRepository();

    if (Injection.locator.isRegistered<SlideRepository>()) {
      Injection.locator.unregister<SlideRepository>();
    }
    Injection.locator.registerSingleton<SlideRepository>(fakeRepo);

    controller = Get.put(ExamController());
  });

  tearDown(() {
    Get.reset();
    if (Injection.locator.isRegistered<SlideRepository>()) {
      Injection.locator.unregister<SlideRepository>();
    }
  });

  // ── submitQuiz — Success ────────────────────────────────────────────────────
  group('ExamController - submitQuiz - Success', () {
    test('returns true when server responds success=true', () async {
      fakeRepo.submitResult = _successResponse();

      final result = await controller.submitQuiz(channelId: 1);

      expect(result, isTrue);
    });

    test('passes channelId correctly', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(channelId: 42);

      expect(fakeRepo.lastChannelId, 42);
    });

    test('passes slideId correctly when provided', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(channelId: 1, slideId: 99);

      expect(fakeRepo.lastSlideId, 99);
    });

    test('uses 0 as default slideId when not provided', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(channelId: 1);

      expect(fakeRepo.lastSlideId, 0);
    });

    test('passes answer list correctly when provided', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(
        channelId: 1,
        slideId: 10,
        answer: [1, 2, 3],
      );

      expect(fakeRepo.lastAnswer, [1, 2, 3]);
    });

    test('uses empty list as default answer when not provided', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(channelId: 1);

      expect(fakeRepo.lastAnswer, isEmpty);
    });

    test('handles empty answer list correctly', () async {
      fakeRepo.submitResult = _successResponse();

      final result = await controller.submitQuiz(
        channelId: 1,
        slideId: 5,
        answer: [],
      );

      expect(result, isTrue);
      expect(fakeRepo.lastAnswer, isEmpty);
    });

    test('handles single answer correctly', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(
        channelId: 1,
        slideId: 5,
        answer: [7],
      );

      expect(fakeRepo.lastAnswer, [7]);
    });

    test('handles multiple answers correctly', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(
        channelId: 10,
        slideId: 20,
        answer: [100, 200, 300, 400],
      );

      expect(fakeRepo.lastAnswer?.length, 4);
    });
  });

  // ── submitQuiz — Failure ────────────────────────────────────────────────────
  group('ExamController - submitQuiz - Failure (success=false)', () {
    test('returns false when server responds success=false', () async {
      fakeRepo.submitResult = _failResponse(message: 'Đáp án chưa đúng');

      final result = await controller.submitQuiz(channelId: 1);

      expect(result, isFalse);
    });

    test('returns false with null message field', () async {
      fakeRepo.submitResult = _failResponse(message: null);

      final result = await controller.submitQuiz(channelId: 1);

      expect(result, isFalse);
    });

    test('returns false even with non-empty answer list', () async {
      fakeRepo.submitResult = _failResponse(message: 'Sai câu hỏi');

      final result = await controller.submitQuiz(
        channelId: 5,
        slideId: 10,
        answer: [1, 2, 3],
      );

      expect(result, isFalse);
    });

    test('still passes correct params to repo on failure', () async {
      fakeRepo.submitResult = _failResponse();

      await controller.submitQuiz(
        channelId: 77,
        slideId: 88,
        answer: [9],
      );

      expect(fakeRepo.lastChannelId, 77);
      expect(fakeRepo.lastSlideId, 88);
      expect(fakeRepo.lastAnswer, [9]);
    });
  });

  // ── submitQuiz — Exception ──────────────────────────────────────────────────
  group('ExamController - submitQuiz - Exception (network/server error)', () {
    test('throws when repo throws', () async {
      fakeRepo.submitException = Exception('Không có mạng');

      expect(
        () => controller.submitQuiz(channelId: 1),
        throwsA(isA<Exception>()),
      );
    });

    test('throws with timeout exception', () async {
      fakeRepo.submitException = Exception('Timeout');

      expect(
        () => controller.submitQuiz(channelId: 1, slideId: 5, answer: [1]),
        throwsA(isA<Exception>()),
      );
    });
  });

  // ── submitQuiz — Edge cases ─────────────────────────────────────────────────
  group('ExamController - submitQuiz - Edge Cases', () {
    test('channelId 0 still calls repo', () async {
      fakeRepo.submitResult = _successResponse();

      final result = await controller.submitQuiz(channelId: 0);

      expect(fakeRepo.lastChannelId, 0);
      expect(result, isTrue);
    });

    test('large channelId is passed correctly', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(channelId: 999999);

      expect(fakeRepo.lastChannelId, 999999);
    });

    test('negative slideId is passed as-is', () async {
      fakeRepo.submitResult = _successResponse();

      await controller.submitQuiz(channelId: 1, slideId: -1);

      // slideId -1 is passed to repo (repo itself decides to exclude it from body)
      expect(fakeRepo.lastSlideId, -1);
    });

    test('success=null in response returns true (not explicitly false)', () async {
      // success=null → condition `success == false` is false → returns true
      fakeRepo.submitResult = ResponseData(
        Success<dynamic>(success: null, message: null),
      );

      final result = await controller.submitQuiz(channelId: 1);

      expect(result, isTrue);
    });
  });
}
