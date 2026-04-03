import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/presentation/training/course/controller_course.dart';
import 'package:base_getx/presentation/training/view/status_widget.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class CoursePage extends StatefulWidget {
  final CourseDetail course;

  const CoursePage({super.key, required this.course});

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  late final CourseController _controller;

  @override
  void initState() {
    _controller = CourseController();
    if (Get.isRegistered<CourseController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getCourseDetail(widget.course.id ?? 0);
    super.initState();
  }

  Widget _buildLesson(Lesson? lesson) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Card(
          child: ListTile(
            leading: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: (lesson?.isPreview == false) ? Colors.grey : Colors.transparent,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.network(
                      '${AppConstants.baseImageUrl}${lesson?.imageUrl ?? ''}',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const SizedBox(
                          width: 22,
                          height: 22,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 16,
                            color: AppColors.background,
                          ),
                        );
                      },
                    ),
                    if (lesson?.isPreview == false)
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.lock,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            title: Text(
              lesson?.name ?? '',
              style: TextStyles.bodyText.copyWith(fontWeight: FontWeight.w500),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (lesson?.userProgress?.completed == true)
                  const StatusWidget(
                    status: 'Đã làm',
                    color: Color(0xFFB8C8FF),
                    textColor: Color(0xFF2D5EFF),
                    fontSize: 12,
                  ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              ],
            ),
            onTap: (lesson?.isPreview == true)
                ? () async {
                    // if (lesson?.slideType == 'quiz') {
                    //   final result = await _controller.getListQuiz(
                    //     lesson?.id ?? 0,
                    //     lesson?.userProgress?.completed ?? false,
                    //   );
                    //   if (!result) return;
                    //   if (_controller.listQuiz.isNotEmpty) {
                    //     lesson?.userProgress?.completed == true
                    //         ? AppRouter.push(
                    //             Pages.examResult,
                    //             data: _controller.listQuiz,
                    //           ).then((value) {
                    //             if (value == true) {
                    //               _controller
                    //                   .getCourseDetail(widget.course.id ?? 0);
                    //             }
                    //           })
                    //         : AppRouter.push(
                    //             Pages.exam,
                    //             data: {
                    //               'channelId': lesson?.id,
                    //               'quiz': _controller.listQuiz,
                    //             },
                    //           ).then((value) {
                    //             if (value == true) {
                    //               _controller
                    //                   .getCourseDetail(widget.course.id ?? 0);
                    //             }
                    //           });
                    //     return;
                    //   }
                    //   return;
                    // }
                    var data = {
                      'lesson': lesson,
                      'channelId': widget.course.id,
                    };
                    if (lesson?.slideType == "document") {
                      Get.toNamed(Routes.pdfViewerPage, arguments: data);
                    } else {
                      Get.toNamed(
                        Routes.video,
                        arguments: data,
                      );
                    }
                  }
                : () {
                    EasyLoading.showToast(
                      'Vui lòng bấm tham gia khóa học để xem',
                      toastPosition: EasyLoadingToastPosition.center,
                    );
                  },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            tileColor: Colors.white,
          ),
        ),
      );

  Widget _buildItem(Category? category, bool initiallyExpanded) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: ExpansionTile(
          title: Text(
            category?.name ?? '',
            style: TextStyles.caption,
          ),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          collapsedBackgroundColor: Colors.white,
          collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          collapsedIconColor: Colors.black,
          initiallyExpanded: initiallyExpanded,
          iconColor: Colors.black,
          childrenPadding: const EdgeInsets.only(left: 8, right: 8),
          children: category?.lessons?.map((e) => _buildLesson(e)).toList() ?? [],
        ),
      );

  Widget _infoItem({String? title, String? content, Widget? child}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title ?? 'Người phụ trách:',
          style: TextStyles.bodyText,
        ),
        child ??
            Text(
              content ?? '',
              style: TextStyles.caption2,
            ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Card(
        child: Obx(
          () {
            final data = _controller.courseDetail;
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          AppConstants.baseImageUrl + (_controller.courseDetail?.imageUrl ?? ''),
                          width: 145,
                          height: 85,
                          fit: BoxFit.fill,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const SizedBox(
                              width: 145,
                              height: 85,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 145,
                              height: 85,
                              color: Colors.grey,
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.white,
                                  size: 50,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(data?.name ?? '', style: TextStyles.title),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _infoItem(title: 'Người phụ trách:', content: ''),
                  const SizedBox(height: 4),
                  _infoItem(
                    title: 'Cập nhật gần nhất:',
                    content: data?.writeDate?.dayMonthYear() ?? '',
                  ),
                  const SizedBox(height: 4),
                  _infoItem(
                    title: 'Thành viên:',
                    content: data?.membersCount.toString() ?? '',
                  ),
                  const SizedBox(height: 4),
                  _infoItem(
                    title: 'Trạng thái:',
                    child: StatusWidget(
                      color: (_controller.isJoined.value == false) ? const Color(0x60ABABAB) : const Color(0x80B0E799),
                      status: (_controller.isJoined.value == false) ? 'Chưa tham gia' : 'Đã tham gia',
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(widget.course.name ?? ''),
      body: SmartRefresher(
        controller: _controller.refreshController,
        child: ListView(
          children: [
            _buildHeader(),
            Obx(
              () {
                return ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: _controller.courseDetail?.categories?.length ?? 0,
                  itemBuilder: (_, index) {
                    final category = _controller.courseDetail?.categories?[index];
                    return _buildItem(
                      category,
                      index == 0,
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => BottomNavigationWidget(
          title: (_controller.isJoined.value) ? 'Làm bài thi' : 'Tham gia khóa học',
          onPress: () {
            if (!_controller.isJoined.value) {
              _controller.joinCourse(widget.course.id ?? 0);
            } else {
              _controller.goToPageTraining(widget.course.id ?? 0);
            }
          },
        ),
      ),
    );
  }
}
