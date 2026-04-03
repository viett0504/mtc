import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/models/culture_content/culture_model.dart';
import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/core/sources/remote/cms_api_service.dart';

class BlogRepository {
  static BlogRepository get call => Injection.locator<BlogRepository>();

  // Future<ListData<Blog>> getBlogPost({type, page, size, typeBlog}) async {
  //   const query =
  //       "{id, blog_id{id, name}, name, subtitle, tag_ids{id, name}, author_id{id, name}, active, is_published, bg_image}";
  //   String filter = '';
  //   if (type != null) {
  //     filter = '[["blog_id","=",$type],["website_published","=",true]]';
  //   } else if (type == null && typeBlog != null) {
  //     filter = '[["website_published","=",true], ["blog_id.type_blog","=","$typeBlog"]]';
  //   } else {
  //     filter = '[["website_published","=",true]]';
  //   }
  //   return ApiService.call().getBlogPost(query, filter, page: page, size: size);
  // }

  Future<CultureModel> getListBlog() async {
    return CmsApiService.call().getListCultureContent();
  }

  // Future<Blog> getBlogDetail(int id) async {
  //   const query =
  //       "{id, blog_id{id, name}, name, subtitle, tag_ids{id, name}, author_id{id, name}, active, is_published, content, bg_image, post_date, website_url}";
  //   return ApiService.call().getBlogDetail(id, query);
  // }

  //Lấy danh sách banner

  Future<BlogFeedResponse> getListBannerWp({
    required String categorySlug,
    int page = 1,
    int perPage = 10,
  }) async {
    return await CmsApiService.call().getListBannerWp(
      categorySlug,
      page,
      perPage,
    );
  }
}
