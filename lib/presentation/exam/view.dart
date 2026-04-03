import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/presentation/exam/controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:icons_plus/icons_plus.dart';

class ExamPage extends StatefulWidget {
  final int channelId; //dành cho câU hỏi random => đi từ màn CoursePage
  final int? slideId; //dành cho câu hỏi video => đi từ videoView
  final List<Quiz> listQuiz;
  final int quizIndex;
  const ExamPage({
    super.key,
    required this.channelId,
    this.slideId,
    required this.listQuiz,
    this.quizIndex = -1,
  });

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> with TickerProviderStateMixin {
  late final ExamController _controller;
  late final TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: widget.listQuiz.length, vsync: this);
    if (widget.quizIndex >= 0) _tabController.animateTo(widget.quizIndex);
    _controller = ExamController();
    if (Get.isRegistered<ExamController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildQuiz(Quiz quiz) => StatefulBuilder(
        builder: (context, state) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: 'Câu hỏi: ',
                    style: TextStyles.title.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      TextSpan(
                        text: quiz.question,
                        style: TextStyles.bodyText,
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Divider(
                    indent: 8,
                    endIndent: 8,
                    color: AppColors.background,
                  ),
                ),
                ...List.generate(
                  quiz.answers?.length ?? 0,
                  (i) => RadioListTile<int>(
                    value: i,
                    groupValue: quiz.select,
                    title: Text(quiz.answers?[i].textValue ?? ''),
                    onChanged: (indexSelect) {
                      state(() {
                        quiz.select = indexSelect ?? 0;
                      });
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _buildQuizWithAnswer(Quiz quiz) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            RichText(
              text: TextSpan(
                text: 'Câu hỏi: ',
                style: TextStyles.title.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                children: [
                  TextSpan(
                    text: quiz.question,
                    style: TextStyles.bodyText,
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Divider(
                indent: 8,
                endIndent: 8,
                color: AppColors.background,
              ),
            ),
            ...List.generate(quiz.answers?.length ?? 0, (i) {
              late final Widget icon;
              late final Color color;
              if (quiz.answers?[i].isCorrect == true) {
                if (quiz.answers?[i].select == true) {
                  icon = const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.greenCheck,
                  );
                } else {
                  icon = const Icon(Icons.radio_button_unchecked_rounded);
                }
                color = AppColors.greenCheck;
              } else {
                if (quiz.answers?[i].select == true) {
                  icon = const Icon(
                    MingCute.close_circle_fill,
                    color: AppColors.redError,
                  );
                  color = AppColors.redError;
                } else {
                  icon = const Icon(Icons.radio_button_unchecked_rounded);
                  color = AppColors.grayText;
                }
              }

              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    icon,
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        quiz.answers?[i].textValue ?? '',
                        style: TextStyles.caption.copyWith(color: color),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      );

  Future _showConfirmDialog(Function() accept) => CustomDialog.showAlertDialog(
        context,
        title: 'Kết thúc bài thi',
        content: 'Bài thi sẽ được kết thúc và chấm điểm!',
        negativeAction: () => Get.back(),
        positiveAction: () {
          Get.back();
          accept();
        },
      );

  int? getSelectedAnswerId(Quiz quiz) {
    if (quiz.select >= 0 && quiz.answers != null && quiz.select < quiz.answers!.length) {
      return quiz.answers![quiz.select].id;
    }
    return null;
  }

  List<int> listAnswersId() {
    List<int> lst = [];
    final selectedAnswerIds = widget.listQuiz
        .expand((quiz) => quiz.answers?.where((a) => a.select == true) ?? <Answer>[]) // 👈 fix
        .map((a) => a.id)
        .whereType<int>()
        .toList();
    lst.addAll(selectedAnswerIds);
    lst.addAll(widget.listQuiz.map((e) => getSelectedAnswerId(e)).whereType<int>().toList());

    return lst;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        'Câu hỏi trắc nghiệm',
        actions: [
          Visibility(
            visible: widget.quizIndex < 0,
            child: IconButton(
              onPressed: () {
                _showConfirmDialog(() async {
                  final result = await _controller.submitQuiz(
                    channelId: widget.channelId,
                    slideId: widget.slideId,
                    answer: listAnswersId(),
                  );
                  if (result) {
                    Get.toNamed(
                      Routes.examResult,
                      arguments: widget.listQuiz,
                    )?.then((value) {
                      if (value == true) {
                        Get.back(result: true);
                      }
                    });
                  }
                });
              },
              icon: const Icon(Icons.check_rounded),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: List.generate(
              widget.listQuiz.length,
              (index) => Tab(
                text: 'Câu ${index + 1}',
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: AppColors.background,
              padding: const EdgeInsets.all(16),
              child: TabBarView(
                controller: _tabController,
                children: List.generate(widget.listQuiz.length, (index) {
                  final quiz = widget.listQuiz[index];
                  final hasSelectedAnswer = quiz.answers?.any((answer) => answer.select == true);

                  return Column(
                    children: [
                      (widget.quizIndex >= 0 || hasSelectedAnswer == true)
                          ? _buildQuizWithAnswer(widget.listQuiz[index])
                          : _buildQuiz(widget.listQuiz[index]),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
