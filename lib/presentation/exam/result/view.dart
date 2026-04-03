import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icons_plus/icons_plus.dart';

class ResultExamPage extends StatefulWidget {
  final List<Quiz> quizResult;

  const ResultExamPage({super.key, required this.quizResult});

  @override
  State<ResultExamPage> createState() => _ResultExamPageState();
}

class _ResultExamPageState extends State<ResultExamPage> with TickerProviderStateMixin {
  final List<Quiz> _listTrue = [];
  final List<Quiz> _listFalse = [];
  final List<Quiz> _listNone = [];
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _prepareData();
  }

  @override
  void dispose() {
    super.dispose();
    _tabController.dispose();
  }

  void _prepareData() {
    for (final quiz in widget.quizResult) {
      final correctIndex = quiz.answers?.indexWhere((e) => e.isCorrect == true) ?? -1;
      final selectedIndex = quiz.select;
      final hasAnySelected = quiz.answers?.any((e) => e.select == true) ?? false;

      if (selectedIndex == correctIndex || hasAnySelected) {
        _listTrue.add(quiz);
      } else if (selectedIndex < 0 && !(quiz.answers?.any((e) => e.select == true) ?? false)) {
        _listNone.add(quiz);
      } else {
        _listFalse.add(quiz);
      }
    }
  }

  Widget _buildTotal() {
    final passed = (_listTrue.length / widget.quizResult.length).roundToDouble() >= 0.7;
    return Container(
      decoration: BoxDecoration(
        color: passed ? AppColors.greenCheck : AppColors.redError,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.all(6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            passed ? Icons.check_circle_rounded : MingCute.close_circle_fill,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            '${passed ? 'Đạt ' : 'Không đạt '}${_listTrue.length}/${widget.quizResult.length}',
            style: TextStyles.caption.copyWith(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListQuiz(List<Quiz> listData) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.count(
          crossAxisCount: 4,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: listData.map((quiz) {
            final quizIndex = widget.quizResult.indexOf(quiz);
            late final Widget icon;
            if (quiz.select < 0) {
              icon = const Icon(Icons.info_rounded, color: AppColors.gray);
            } else if (quiz.select == quiz.answers?.indexWhere((e) => e.isCorrect == true)) {
              icon = const Icon(
                Icons.check_circle_rounded,
                color: AppColors.greenCheck,
              );
            } else {
              icon = const Icon(
                MingCute.close_circle_fill,
                color: AppColors.redError,
              );
            }
            return InkWell(
              onTap: () {
                Get.toNamed(
                  Routes.exam,
                  arguments: {
                    'quiz': widget.quizResult,
                    'quizIndex': quizIndex,
                  },
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.background,
                    width: 1.5,
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      'Câu ${quizIndex + 1}',
                      style: TextStyles.caption,
                    ),
                    icon,
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        'Kết quả',
        onPressedBack: () {
          Get.back(result: true);
        },
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        margin: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildTotal(),
            const SizedBox(height: 8),
            TabBar(
              controller: _tabController,
              tabAlignment: TabAlignment.fill,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: AppColors.background,
              indicatorWeight: 3,
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Text('∑', style: TextStyles.title),
                      Text(widget.quizResult.length.toString()),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.greenCheck,
                      ),
                      Text(_listTrue.length.toString()),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Icon(
                        MingCute.close_circle_fill,
                        color: AppColors.redError,
                      ),
                      Text(_listFalse.length.toString()),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Icon(Icons.info_rounded, color: AppColors.gray),
                      Text(_listNone.length.toString()),
                    ],
                  ),
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildListQuiz(widget.quizResult),
                  _buildListQuiz(_listTrue),
                  _buildListQuiz(_listFalse),
                  _buildListQuiz(_listNone),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
