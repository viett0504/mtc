import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MonthYearRangeResult {
  final DateTime startMonth;
  final DateTime endMonth;

  MonthYearRangeResult({
    required this.startMonth,
    required this.endMonth,
  });
}

class CustomMonthYearRangePicker {
  static Future<MonthYearRangeResult?> showMonthYearRangePickerDialog(
    BuildContext context, {
    String title = 'Chọn khoảng thời gian',
    DateTime? initialStartMonth,
    DateTime? initialEndMonth,
    DateTime? firstMonth,
    DateTime? lastMonth,
    bool haveCancelBtn = true,
  }) {
    return showModalBottomSheet<MonthYearRangeResult>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          topLeft: Radius.circular(20),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => _MonthYearRangePickerContent(
        title: title,
        initialStartMonth: initialStartMonth,
        initialEndMonth: initialEndMonth,
        firstMonth: firstMonth,
        lastMonth: lastMonth,
        haveCancelBtn: haveCancelBtn,
      ),
    );
  }
}

class _MonthYearRangePickerContent extends StatefulWidget {
  final String title;
  final DateTime? initialStartMonth;
  final DateTime? initialEndMonth;
  final DateTime? firstMonth;
  final DateTime? lastMonth;
  final bool haveCancelBtn;

  const _MonthYearRangePickerContent({
    required this.title,
    this.initialStartMonth,
    this.initialEndMonth,
    this.firstMonth,
    this.lastMonth,
    required this.haveCancelBtn,
  });

  @override
  State<_MonthYearRangePickerContent> createState() => _MonthYearRangePickerContentState();
}

class _MonthYearRangePickerContentState extends State<_MonthYearRangePickerContent>
    with SingleTickerProviderStateMixin {
  DateTime? _startMonth;
  DateTime? _endMonth;
  int _currentYear = DateTime.now().year;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<String> _monthNames = [
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12',
  ];

  @override
  void initState() {
    super.initState();
    _startMonth = widget.initialStartMonth;
    _endMonth = widget.initialEndMonth;
    _currentYear = widget.initialStartMonth?.year ?? DateTime.now().year;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Tính số tháng giữa 2 DateTime
  int _calculateMonthDifference(DateTime start, DateTime end) {
    return (end.year - start.year) * 12 + (end.month - start.month) + 1;
  }

  // Kiểm tra xem tháng có thể chọn được không (chỉ cho phép range 3 tháng)
  bool _isMonthSelectable(int month) {
    if (_startMonth == null) return true; // Tháng đầu tiên luôn chọn được
    if (_endMonth != null) return true; // Đã có cả 2 tháng, cho phép chọn lại

    final selectedMonth = DateTime(_currentYear, month);
    final monthDiff = _calculateMonthDifference(
      _startMonth!.isBefore(selectedMonth) ? _startMonth! : selectedMonth,
      _startMonth!.isBefore(selectedMonth) ? selectedMonth : _startMonth!,
    );

    // Chỉ cho phép chọn nếu khoảng cách <= 3 tháng
    return monthDiff <= 3;
  }

  void _onMonthSelected(int month) {
    final selectedMonth = DateTime(_currentYear, month);

    // Kiểm tra xem tháng có thể chọn được không
    if (!_isMonthSelectable(month)) {
      // Hiển thị thông báo
      Get.snackbar(
        'Thông báo',
        'Chỉ được chọn khoảng thời gian 3 tháng liên tiếp',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade900,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
      );
      return;
    }

    setState(() {
      if (_startMonth == null) {
        // Chọn tháng đầu tiên
        _startMonth = selectedMonth;
        _endMonth = null;
      } else if (_endMonth == null) {
        // Chọn tháng thứ 2
        if (selectedMonth.isBefore(_startMonth!)) {
          _endMonth = _startMonth;
          _startMonth = selectedMonth;
        } else {
          _endMonth = selectedMonth;
        }
      } else {
        // Đã có cả 2 tháng, reset và chọn lại
        _startMonth = selectedMonth;
        _endMonth = null;
      }
    });
  }

  void _changeYear(int delta) {
    _animationController.reset();
    setState(() {
      _currentYear += delta;
    });
    _animationController.forward();
  }

  bool _isInRange(int month) {
    if (_startMonth == null || _endMonth == null) return false;
    final checkMonth = DateTime(_currentYear, month);
    return checkMonth.isAfter(_startMonth!) && checkMonth.isBefore(_endMonth!);
  }

  bool _isRangeStart(int month) {
    if (_startMonth == null) return false;
    return _startMonth!.year == _currentYear && _startMonth!.month == month;
  }

  bool _isRangeEnd(int month) {
    if (_endMonth == null) return false;
    return _endMonth!.year == _currentYear && _endMonth!.month == month;
  }

  String _getRangeText() {
    if (_startMonth == null) return 'Chọn tháng bắt đầu';
    if (_endMonth == null) return 'Chọn tháng kết thúc (tối đa 3 tháng)';

    final months = (_endMonth!.year - _startMonth!.year) * 12 + (_endMonth!.month - _startMonth!.month) + 1;
    return '${_formatMonth(_startMonth!)} - ${_formatMonth(_endMonth!)} ($months tháng)';
  }

  String _formatMonth(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          topLeft: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyles.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.close_rounded,
                        size: 24,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Range Display
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.1),
                  AppColors.primary.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.date_range_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _getRangeText(),
                    style: TextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                if (_startMonth != null)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _startMonth = null;
                          _endMonth = null;
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.clear_rounded,
                          size: 18,
                          color: AppColors.primary.withOpacity(0.8),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Year Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _changeYear(-1),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    'Năm $_currentYear',
                    style: TextStyles.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _changeYear(1),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Month Grid
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 2.2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    final month = index + 1;
                    final isStart = _isRangeStart(month);
                    final isEnd = _isRangeEnd(month);
                    final inRange = _isInRange(month);
                    final isSelected = isStart || isEnd;
                    final isSelectable = _isMonthSelectable(month);

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isSelectable ? () => _onMonthSelected(month) : null,
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.primary.withOpacity(0.8),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isSelected
                                ? null
                                : inRange
                                    ? AppColors.primary.withOpacity(0.15)
                                    : !isSelectable
                                        ? Colors.grey.shade200
                                        : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : inRange
                                      ? AppColors.primary.withOpacity(0.4)
                                      : !isSelectable
                                          ? Colors.grey.shade300
                                          : Colors.grey.shade200,
                              width: isSelected ? 2 : 1.5,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _monthNames[index],
                            style: TextStyles.caption.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : inRange
                                      ? AppColors.primary
                                      : !isSelectable
                                          ? Colors.grey.shade400
                                          : AppColors.darkText,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Buttons
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  if (widget.haveCancelBtn) ...[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Get.back(),
                        child: Text(
                          'Huỷ',
                          style: TextStyles.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      onPressed: (_startMonth != null && _endMonth != null)
                          ? () {
                              // Kiểm tra lần cuối trước khi xác nhận
                              final monthDiff = _calculateMonthDifference(_startMonth!, _endMonth!);
                              if (monthDiff != 3) {
                                Get.snackbar(
                                  'Lỗi',
                                  'Vui lòng chọn đúng 3 tháng liên tiếp',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.red.shade100,
                                  colorText: Colors.red.shade900,
                                  margin: const EdgeInsets.all(16),
                                  borderRadius: 12,
                                );
                                return;
                              }

                              Get.back(
                                result: MonthYearRangeResult(
                                  startMonth: _startMonth!,
                                  endMonth: _endMonth!,
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        'Xác nhận',
                        style: TextStyles.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
