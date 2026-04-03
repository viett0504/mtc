import 'package:intl/intl.dart';

extension DateTimeExt on DateTime {
  String yearMonthDay() {
    try {
      final formatter = DateFormat('yyyy/MM/dd');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String dayMonthYear() {
    try {
      final formatter = DateFormat('dd/MM/yyyy');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String monthYear() {
    try {
      final formatter = DateFormat('MM-yyyy');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String monthYearText() {
    try {
      final formatter = DateFormat('MMMM/yyyy', 'vi');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String fullDateTime() {
    try {
      final formatter = DateFormat('dd-MM-yyyy HH:mm');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String fullDateTimeSlash() {
    try {
      final formatter = DateFormat('dd/MM/yyyy HH:mm');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String fullDateTimeHourFirst() {
    try {
      final formatter = DateFormat('HH:mm dd/MM/yyyy');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String fullDayNameTime() {
    try {
      final formatter = DateFormat('EEEE dd/MM/yyyy', 'vi');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String fullDateTimeComma() {
    try {
      final formatter = DateFormat('dd/MM/yyyy, HH:mm');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  String hourMinute() {
    try {
      final formatter = DateFormat('HH:mm');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String fullDateTimeQuery() {
    try {
      final formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String fullHour() {
    try {
      final formatter = DateFormat('HH:mm:ss');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }

  String dayMonthYearPost() {
    try {
      final formatter = DateFormat('yyyy-MM-dd');
      return formatter.format(this);
    } catch (_) {
      return '';
    }
  }


  
}
