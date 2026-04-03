import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:intl/intl.dart';

extension StringExtensions on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }

  String fullDateTimeString() {
    try {
      final format = DateFormat('yyyy-MM-dd HH:mm:ss');
      final dateTime = format.parse(this);
      return dateTime.fullDateTime();
    } catch (_) {
      return '';
    }
  }

  String getInitials() => trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase())
      .take(2)
      .join('');

  String fullDayNameTime() {
    try {
      final format = DateFormat('yyyy-MM-dd HH:mm:ss');
      final dateTime = format.parse(this);
      return dateTime.fullDayNameTime();
    } catch (_) {
      return '';
    }
  }

  String fullDayNameTimeFormat() {
    try {
      final format = DateFormat('yyyy-MM-dd');
      final dateTime = format.parse(this);
      return dateTime.fullDayNameTime();
    } catch (_) {
      return '';
    }
  }

  String fullHour() {
    try {
      final format = DateFormat('yyyy-MM-dd HH:mm:ss');
      final dateTime = format.parse(this);
      return dateTime.fullHour();
    } catch (_) {
      return '';
    }
  }

  String fullHour2({String? format}) {
    try {
      final format = DateFormat('yyyy-MM-dd HH:mm');
      final dateTime = format.parse(this);
      return dateTime.fullHour();
    } catch (_) {
      return '';
    }
  }

  String fullDateTimeHourFirst() {
    try {
      final format = DateFormat('yyyy-MM-dd HH:mm:ss');
      final dateTime = format.parse(this);
      return dateTime.fullDateTimeHourFirst();
    } catch (_) {
      return '';
    }
  }

  DateTime toDateTime() {
    final format = DateFormat('yyyy-MM-dd HH:mm:ss');
    return format.parse(this);
  }

  DateTime? toDateTime2({String pattern = 'yyyy-MM-dd HH:mm'}) {
    try {
      if (isEmpty || this == 'false') return null;
      return DateFormat(pattern).parse(this);
    } catch (e) {
      return null;
    }
  }

  DateTime? toDateTimeAll() {
    final formats = [
      DateFormat('yyyy-MM-dd HH:mm:ss'),
      DateFormat('yyyy-MM-dd HH:mm'),
      DateFormat("yyyy-MM-dd'T'HH:mm:ss"), // ISO format có chữ T
      DateFormat('yyyy-MM-dd'),
    ];

    for (var format in formats) {
      try {
        return format.parse(this);
      } catch (_) {}
    }
    return null; // hoặc throw nếu bạn muốn crash để debug
  }

  String fromDateString() {
    try {
      final format = DateFormat('yyyy-MM-dd');
      final dateTime = format.parse(this);
      return dateTime.dayMonthYear();
    } catch (_) {
      return '';
    }
  }

  String dayMonthYear() {
    try {
      final formatter = DateFormat('dd/MM/yyyy');
      final dateTime = formatter.parse(this);
      return dateTime.dayMonthYear();
    } catch (_) {
      return '';
    }
  }

  String fromDateStrings() {
    if (isEmpty) return '';

    try {
      final date = DateTime.parse(this);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return this; // Return original string if parse fails
    }
  }

  /// Convert string date to formatted date with day name
  /// Output: "Thứ 2, 15/01/2024"
  String fromDateStringWithDay() {
    if (isEmpty) return '';

    try {
      final date = DateTime.parse(this);
      final weekdays = ['CN', 'Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7'];
      final dayName = weekdays[date.weekday % 7];
      return '$dayName, ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return this;
    }
  }

  /// Convert string date to DateTime object
  DateTime? toDateTimes() {
    if (isEmpty) return null;

    try {
      return DateTime.parse(this);
    } catch (e) {
      return null;
    }
  }

  // Trong file string_extension.dart
  String formatVietnamTime() {
    if (isEmpty) return '---';
    try {
      DateTime utcTime = DateTime.parse(this).toUtc();
      DateTime vietnamTime = utcTime.add(const Duration(hours: 7));
      return '${vietnamTime.day.toString().padLeft(2, '0')}/'
          '${vietnamTime.month.toString().padLeft(2, '0')}/'
          '${vietnamTime.year}';
    } catch (e) {
      return '---';
    }
  }
}
