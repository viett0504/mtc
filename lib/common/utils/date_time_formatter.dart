import 'package:intl/intl.dart';

class DateFormatterUtil {
  /// Format date string like '2024-06-06T08:00:00' to '2024/06/06 08:00'
  static String? formatFull(String? rawDateTime) {
    if (rawDateTime == null) return null;
    try {
      final date = DateTime.parse(rawDateTime);
      return DateFormat('yyyy/MM/dd HH:mm').format(date);
    } catch (e) {
      return null;
    }
  }

  /// Format date only: '2024-06-06T08:00:00' → '2024/06/06'
  static String? formatDateOnly(String? rawDateTime) {
    if (rawDateTime == null) return null;
    try {
      final date = DateTime.parse(rawDateTime);
      return DateFormat('yyyy/MM/dd').format(date);
    } catch (e) {
      return null;
    }
  }

  static String? formatYMD(String? rawDateTime) {
    if (rawDateTime == null) return null;
    try {
      final date = DateTime.parse(rawDateTime);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return null;
    }
  }

  /// Format time only: '2024-06-06T08:00:00' → '08:00'
  static String? formatTimeOnly(String? rawDateTime) {
    if (rawDateTime == null) return null;
    try {
      final date = DateTime.parse(rawDateTime);
      return DateFormat('HH:mm').format(date);
    } catch (e) {
      return null;
    }
  }

  String formatHour(String rawDateTime) {
    try {
      final dateTime = DateFormat("yyyy-MM-dd HH:mm:ss").parse(rawDateTime);
      return DateFormat("HH:mm").format(dateTime); // chỉ lấy giờ:phút
    } catch (e) {
      return rawDateTime; // fallback nếu sai định dạng
    }
  }

  String formatHourSecond(String rawDateTime) {
    try {
      final dateTime = DateFormat("yyyy-MM-dd HH:mm:ss").parse(rawDateTime);
      return DateFormat("HH:mm:ss").format(dateTime); // chỉ lấy giờ:phút
    } catch (e) {
      return rawDateTime; // fallback nếu sai định dạng
    }
  }

  /// Add optional hour shift if needed
  static String? formatWithHourOffset(String? rawDateTime, {int offsetHours = 0}) {
    if (rawDateTime == null) return null;
    try {
      DateTime date = DateTime.parse(rawDateTime);
      if (offsetHours != 0) date = date.add(Duration(hours: offsetHours));
      return DateFormat('yyyy/MM/dd HH:mm').format(date);
    } catch (e) {
      return null;
    }
  }

  static String? formatDate(DateTime? date, {String? formatter}) {
    if (date == null) return null;
    return DateFormat(formatter ?? 'yyyy-MM-dd HH:mm:ss').format(date);
  }
}
