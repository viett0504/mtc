import 'package:intl/intl.dart';

String formatCurrency(double? value) {
  if (value == null) return '--';
  final formatter = NumberFormat('#,##0', 'vi_VN');
  return formatter.format(value)+' đ';
}