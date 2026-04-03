// cms_api_service.dart (Mới tạo cho CMS)
import 'package:base_getx/config/network/dio_manager.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/models/culture_content/culture_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'cms_api_service.g.dart';

@RestApi(baseUrl: '', parser: Parser.JsonSerializable)
abstract class CmsApiService {
  factory CmsApiService(Dio dio, {String baseUrl, ParseErrorLogger? errorLogger}) = _CmsApiService;

  static CmsApiService call({
    bool showDefaultError = true,
    bool dismissLoading = true,
  }) =>
      CmsApiService(
        DioManager.getDio(
          showDefaultError: showDefaultError,
          dismissLoading: dismissLoading,
        ),
        baseUrl: AppConstants.cmsBaseUrl, // CMS URL
      );

  @GET('/wp-json/blog-posts/v1/by-category')
  Future<BlogFeedResponse> getListBannerWp(
    @Query('category_slug') String categorySlug,
    @Query('page') int page,
    @Query('per_page') int perPage,
  );
  @GET('/wp-json/blog-posts/v1/by-category')
  Future<BlogFeedResponse> getListBlog(
    @Query('category_slug') String categorySlug,
    @Query('page') int page,
    @Query('per_page') int perPage,
  );
  @GET('/wp-json/blog-posts/v1/categories')
  Future<CultureModel> getListCultureContent();
}
