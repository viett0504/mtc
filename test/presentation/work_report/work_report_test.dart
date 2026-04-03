import 'package:base_getx/presentation/work_report/work_report_page.dart';
import 'package:base_getx/presentation/work_report/view/overall.dart';
import 'package:base_getx/presentation/work_report/view/my_work.dart';
import 'package:base_getx/presentation/work_report/view/my_assignment.dart';
import 'package:base_getx/presentation/work_report/work_report_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  group('WorkReportController Unit Tests', () {
    test('initial state', () {
      final controller = WorkReportController();
      expect(controller.isActiveFilter.value, isFalse);
    });

    test('update isActiveFilter', () {
      final controller = WorkReportController();
      controller.isActiveFilter.value = true;
      expect(controller.isActiveFilter.value, isTrue);
    });
  });

  group('WorkReportPage Widget Tests', () {
    testWidgets('Tab switching and initial view', (WidgetTester tester) async {
       // Set a larger screen size to avoid overflow
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const GetMaterialApp(
          home: WorkReportPage(),
        ),
      );

      expect(find.text('Báo cáo công việc'), findsOneWidget);
      expect(find.text('Tổng quan'), findsOneWidget);
      expect(find.byType(Overall), findsOneWidget);

      await tester.tap(find.text('Việc của tôi'));
      await tester.pumpAndSettle();
      expect(find.byType(MyWork), findsOneWidget);

      await tester.tap(find.text('Việc tôi giao'));
      await tester.pumpAndSettle();
      expect(find.byType(MyAssignment), findsOneWidget);
    });

    testWidgets('Navigation to FilterReport', (WidgetTester tester) async {
      // Set a larger screen size to avoid overflow
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const GetMaterialApp(
          home: WorkReportPage(),
        ),
      );

      // Find by icon chevron_right (there might be multiple, take the first one in Overall)
      await tester.tap(find.byIcon(Icons.chevron_right).first);
      await tester.pumpAndSettle();

      expect(find.text('Bộ lọc'), findsWidgets);
      expect(find.text('Dự án'), findsOneWidget);
      expect(find.text('Thời gian'), findsOneWidget);
    });
  });
}
