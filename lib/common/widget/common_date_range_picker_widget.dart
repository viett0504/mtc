import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/widgets/custom_dialog_date_timer.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CommonDateRangePicker extends StatefulWidget {
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final Function(DateTime start, DateTime end) onDateChanged;
  final bool? isRealTime;

  const CommonDateRangePicker({
    super.key,
    this.initialStartDate,
    this.initialEndDate,
    required this.onDateChanged,
    this.isRealTime = false,
  });

  @override
  State<CommonDateRangePicker> createState() => _CommonDateRangePickerState();
}

class _CommonDateRangePickerState extends State<CommonDateRangePicker> {
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate ?? DateTime.now().subtract(const Duration(days: 7));
    _endDate = widget.initialEndDate ?? DateTime.now();
  }

  String _formatVN(DateTime date) => DateFormat('dd/MM/yyyy', 'vi_VN').format(date);

  Future<void> _showRangePicker(BuildContext context) async {
    final result = await CustomDialogDateTimer.showDateRangePickerDialog(
      context,
      title: 'Chọn khoảng thời gian',
      initialStartDate: _startDate,
      initialEndDate: _endDate,
      lastDate: widget.isRealTime == true ? DateTime.now() : DateTime(2100),
    );

    if (result != null) {
      setState(() {
        _startDate = result.startDate;
        _endDate = result.endDate;
      });
      widget.onDateChanged(result.startDate, result.endDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => _showRangePicker(context),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        elevation: 1,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '${_formatVN(_startDate)} - ${_formatVN(_endDate)}',
              style: TextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.calendar_month_outlined, color: AppColors.primary),
        ],
      ),
    );
  }
}
