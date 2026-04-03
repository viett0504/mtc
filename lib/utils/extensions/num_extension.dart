import 'package:intl/intl.dart';

extension CurrencyExt on num {
  String toCurrencyStr() {
    if (isNaN) {
      return '0 đ';
    }
    final format = NumberFormat("###,###.###", "vi_VN");
    final formatted = format
        .format(this)
        .replaceAll(',', '*')
        .replaceAll('.', ',')
        .replaceAll('*', '.');

    return '$formatted đ';
  }
}
