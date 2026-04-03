import 'package:base_getx/core/models/human_resource/human_resource_model.dart';
import 'package:base_getx/presentation/human_resources/human_resource_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  late HumanResourceController controller;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    Get.reset();
    Get.testMode = true;
    controller = Get.put(HumanResourceController());
  });

  tearDown(() {
    Get.reset();
  });

  // ── menuSections — top-level structure ────────────────────────────────────────
  group('HumanResourceController - menuSections structure', () {
    test('returns exactly 3 sections', () {
      expect(controller.menuSections.length, 3);
    });

    test('section 0 title is "Thông tin cá nhân"', () {
      expect(controller.menuSections[0].title, 'Thông tin cá nhân');
    });

    test('section 1 title is "Chấm công & Thời gian"', () {
      expect(controller.menuSections[1].title, 'Chấm công & Thời gian');
    });

    test('section 2 title is "Nghỉ phép & Đăng ký"', () {
      expect(controller.menuSections[2].title, 'Nghỉ phép & Đăng ký');
    });

    test('section 0 has exactly 2 items', () {
      expect(controller.menuSections[0].items.length, 2);
    });

    test('section 1 has exactly 3 items', () {
      expect(controller.menuSections[1].items.length, 3);
    });

    test('section 2 has exactly 5 items', () {
      expect(controller.menuSections[2].items.length, 5);
    });

    test('total items across all sections is 10', () {
      final totalItems = controller.menuSections
          .fold<int>(0, (sum, section) => sum + section.items.length);
      expect(totalItems, 10);
    });
  });

  // ── Section 0: Thông tin cá nhân ─────────────────────────────────────────────
  group('HumanResourceController - Section 0: Thông tin cá nhân', () {
    late List<MenuItemModel> items;

    setUp(() {
      items = controller.menuSections[0].items;
    });

    test('item 0 title is "Hồ sơ cơ bản"', () {
      expect(items[0].title, 'Hồ sơ cơ bản');
    });

    test('item 0 has non-empty iconPath', () {
      expect(items[0].iconPath, isNotEmpty);
    });

    test('item 0 has onTap callback', () {
      expect(items[0].onTap, isNotNull);
    });

    test('item 0 shouldShow is null (always visible)', () {
      expect(items[0].shouldShow, isNull);
    });

    test('item 1 title is "Phiếu lương"', () {
      expect(items[1].title, 'Phiếu lương');
    });

    test('item 1 has non-empty iconPath', () {
      expect(items[1].iconPath, isNotEmpty);
    });

    test('item 1 has onTap callback', () {
      expect(items[1].onTap, isNotNull);
    });

    test('item 1 shouldShow is null (always visible)', () {
      expect(items[1].shouldShow, isNull);
    });
  });

  // ── Section 1: Chấm công & Thời gian ─────────────────────────────────────────
  group('HumanResourceController - Section 1: Chấm công & Thời gian', () {
    late List<MenuItemModel> items;

    setUp(() {
      items = controller.menuSections[1].items;
    });

    test('item 0 title is "Sửa giờ vào - ra"', () {
      expect(items[0].title, 'Sửa giờ vào - ra');
    });

    test('item 0 has non-empty iconPath', () {
      expect(items[0].iconPath, isNotEmpty);
    });

    test('item 0 has onTap callback', () {
      expect(items[0].onTap, isNotNull);
    });

    test('item 0 shouldShow is null (always visible)', () {
      expect(items[0].shouldShow, isNull);
    });

    test('item 1 title is "Bảng công"', () {
      expect(items[1].title, 'Bảng công');
    });

    test('item 1 has non-empty iconPath', () {
      expect(items[1].iconPath, isNotEmpty);
    });

    test('item 1 shouldShow is null (always visible)', () {
      expect(items[1].shouldShow, isNull);
    });

    test('item 2 title is "Lịch sử chấm công"', () {
      expect(items[2].title, 'Lịch sử chấm công');
    });

    test('item 2 has non-empty iconPath', () {
      expect(items[2].iconPath, isNotEmpty);
    });

    test('item 2 shouldShow is null (always visible)', () {
      expect(items[2].shouldShow, isNull);
    });
  });

  // ── Section 2: Nghỉ phép & Đăng ký ───────────────────────────────────────────
  group('HumanResourceController - Section 2: Nghỉ phép & Đăng ký', () {
    late List<MenuItemModel> items;

    setUp(() {
      items = controller.menuSections[2].items;
    });

    test('item 0 title is "Đăng ký nghỉ"', () {
      expect(items[0].title, 'Đăng ký nghỉ');
    });

    test('item 0 shouldShow is null (always visible)', () {
      expect(items[0].shouldShow, isNull);
    });

    test('item 1 title is "Đề nghị đổi ca"', () {
      expect(items[1].title, 'Đề nghị đổi ca');
    });

    test('item 1 shouldShow is NOT null (conditional visibility)', () {
      expect(items[1].shouldShow, isNotNull);
    });

    test('item 1 shouldShow returns false (allocation shift is disabled)', () {
      // _isAllocationShift() is hardcoded to return false
      expect(items[1].shouldShow!(), isFalse);
    });

    test('item 2 title is "Đăng ký OT"', () {
      expect(items[2].title, 'Đăng ký OT');
    });

    test('item 2 shouldShow is null (always visible)', () {
      expect(items[2].shouldShow, isNull);
    });

    test('item 3 title is "Đăng ký công tác - Đào Tạo"', () {
      expect(items[3].title, 'Đăng ký công tác - Đào Tạo');
    });

    test('item 3 shouldShow is null (always visible)', () {
      expect(items[3].shouldShow, isNull);
    });

    test('item 4 title is "Đăng ký làm việc tại nhà"', () {
      expect(items[4].title, 'Đăng ký làm việc tại nhà');
    });

    test('item 4 shouldShow is null (always visible)', () {
      expect(items[4].shouldShow, isNull);
    });

    test('all items have non-empty iconPath', () {
      for (final item in items) {
        expect(item.iconPath, isNotEmpty, reason: '"${item.title}" has empty iconPath');
      }
    });

    test('all items have onTap callback', () {
      for (final item in items) {
        expect(item.onTap, isNotNull, reason: '"${item.title}" has null onTap');
      }
    });
  });

  // ── menuSections — all items have required fields ─────────────────────────────
  group('HumanResourceController - all menu items have required fields', () {
    test('every item in every section has a non-empty title', () {
      for (final section in controller.menuSections) {
        for (final item in section.items) {
          expect(item.title, isNotEmpty,
              reason: 'item in "${section.title}" has empty title');
        }
      }
    });

    test('every item in every section has a non-empty iconPath', () {
      for (final section in controller.menuSections) {
        for (final item in section.items) {
          expect(item.iconPath, isNotEmpty,
              reason: '"${item.title}" in "${section.title}" has empty iconPath');
        }
      }
    });

    test('every item in every section has an onTap callback', () {
      for (final section in controller.menuSections) {
        for (final item in section.items) {
          expect(item.onTap, isNotNull,
              reason: '"${item.title}" in "${section.title}" has null onTap');
        }
      }
    });

    test('menuSections getter is called twice returns same structure', () {
      final first = controller.menuSections;
      final second = controller.menuSections;
      expect(first.length, second.length);
      for (int i = 0; i < first.length; i++) {
        expect(first[i].title, second[i].title);
        expect(first[i].items.length, second[i].items.length);
      }
    });
  });

  // ── _isAllocationShift ────────────────────────────────────────────────────────
  group('HumanResourceController - _isAllocationShift (via shouldShow)', () {
    test('only "Đề nghị đổi ca" has shouldShow set', () {
      final allItems = controller.menuSections
          .expand((s) => s.items)
          .toList();
      final itemsWithShouldShow = allItems.where((i) => i.shouldShow != null);
      expect(itemsWithShouldShow.length, 1);
      expect(itemsWithShouldShow.first.title, 'Đề nghị đổi ca');
    });

    test('shouldShow for "Đề nghị đổi ca" is a callable function', () {
      final doiCaItem = controller.menuSections
          .expand((s) => s.items)
          .firstWhere((i) => i.title == 'Đề nghị đổi ca');
      expect(doiCaItem.shouldShow, isA<bool Function()>());
    });

    test('shouldShow() always returns false (allocation shift hardcoded off)', () {
      final doiCaItem = controller.menuSections
          .expand((s) => s.items)
          .firstWhere((i) => i.title == 'Đề nghị đổi ca');
      // Call multiple times to verify determinism
      expect(doiCaItem.shouldShow!(), isFalse);
      expect(doiCaItem.shouldShow!(), isFalse);
      expect(doiCaItem.shouldShow!(), isFalse);
    });
  });

  // ── Models ────────────────────────────────────────────────────────────────────
  group('MenuItemModel', () {
    test('constructs with required fields', () {
      bool tapped = false;
      final item = MenuItemModel(
        title: 'Test',
        iconPath: '/icons/test.png',
        onTap: () => tapped = true,
      );
      expect(item.title, 'Test');
      expect(item.iconPath, '/icons/test.png');
      expect(item.shouldShow, isNull);

      item.onTap();
      expect(tapped, isTrue);
    });

    test('shouldShow can be set and called', () {
      final item = MenuItemModel(
        title: 'Conditional',
        iconPath: '/icons/cond.png',
        onTap: () {},
        shouldShow: () => true,
      );
      expect(item.shouldShow!(), isTrue);
    });

    test('shouldShow returning false is possible', () {
      final item = MenuItemModel(
        title: 'Hidden',
        iconPath: '/icons/hidden.png',
        onTap: () {},
        shouldShow: () => false,
      );
      expect(item.shouldShow!(), isFalse);
    });
  });

  group('MenuSectionModel', () {
    test('constructs with title and items', () {
      final section = MenuSectionModel(
        title: 'Nhóm test',
        items: [
          MenuItemModel(title: 'A', iconPath: '/a.png', onTap: () {}),
          MenuItemModel(title: 'B', iconPath: '/b.png', onTap: () {}),
        ],
      );
      expect(section.title, 'Nhóm test');
      expect(section.items.length, 2);
      expect(section.items[0].title, 'A');
      expect(section.items[1].title, 'B');
    });

    test('items list can be empty', () {
      final section = MenuSectionModel(title: 'Empty', items: []);
      expect(section.items, isEmpty);
    });
  });
}
