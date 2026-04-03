import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';

class DateTimePickerContent extends StatefulWidget {
  final String? title;
  final DateTime? minDate;
  final DateTime? maxDate;
  final int intervalMinute;
  final DateTime? initDate;

  const DateTimePickerContent({
    super.key,
    this.title,
    this.minDate,
    this.maxDate,
    this.intervalMinute = 15,
    this.initDate,
  });

  @override
  State<DateTimePickerContent> createState() => _DateTimePickerContentState();
}

class _DateTimePickerContentState extends State<DateTimePickerContent> {
  late DateTime selectedDate;
  late TimeOfDay selectedTime;

  final dateController = TextEditingController();
  final hourController = TextEditingController();
  final minuteController = TextEditingController();

  final hourFocus = FocusNode();
  final minuteFocus = FocusNode();

  bool isManualInput = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    final initialDateTime = widget.initDate ?? widget.minDate ?? DateTime.now();
    selectedDate = DateTime(initialDateTime.year, initialDateTime.month, initialDateTime.day);

    final roundedMinute = (initialDateTime.minute ~/ widget.intervalMinute) * widget.intervalMinute;
    selectedTime = TimeOfDay(hour: initialDateTime.hour, minute: roundedMinute);

    _updateControllers();
  }

  void _updateControllers() {
    dateController.text = DateFormat('dd/MM/yyyy').format(selectedDate);
    hourController.text = selectedTime.hour.toString().padLeft(2, '0');
    minuteController.text = selectedTime.minute.toString().padLeft(2, '0');
  }

  DateTime get combinedDateTime => DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );

  bool _validateDateTime(DateTime dateTime) {
    if (widget.minDate != null && dateTime.isBefore(widget.minDate!)) {
      setState(() {
        errorMessage = 'Thời gian không được trước ${DateFormat('dd/MM/yyyy HH:mm').format(widget.minDate!)}';
      });
      return false;
    }
    if (widget.maxDate != null && dateTime.isAfter(widget.maxDate!)) {
      setState(() {
        errorMessage = 'Thời gian không được sau ${DateFormat('dd/MM/yyyy HH:mm').format(widget.maxDate!)}';
      });
      return false;
    }
    setState(() => errorMessage = null);
    return true;
  }

  void _validateManualInput() {
    try {
      final hour = int.parse(hourController.text);
      final minute = int.parse(minuteController.text);
      if (hour < 0 || hour > 23) {
        setState(() => errorMessage = 'Giờ phải từ 00 đến 23');
        return;
      }
      if (minute < 0 || minute > 59) {
        setState(() => errorMessage = 'Phút phải từ 00 đến 59');
        return;
      }
      selectedTime = TimeOfDay(hour: hour, minute: minute);
      _validateDateTime(combinedDateTime);
    } catch (e) {
      setState(() => errorMessage = 'Vui lòng nhập giờ hợp lệ');
    }
  }

  // Hàm mở lịch Việt Nam custom
  void _showVietnameseCalendar() async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VietnameseCalendarPicker(
        initialDate: selectedDate,
        minDate: widget.minDate ?? DateTime(2000),
        maxDate: widget.maxDate ?? DateTime(2030),
      ),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        _updateControllers();
        _validateDateTime(combinedDateTime);
      });
    }
  }

  @override
  void dispose() {
    dateController.dispose();
    hourController.dispose();
    minuteController.dispose();
    hourFocus.dispose();
    minuteFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(bottom: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title ?? 'Chọn ngày giờ',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Chọn chế độ
          Row(
            children: [
              Expanded(
                child: _ModeToggleButton(
                  icon: Icons.calendar_today,
                  label: 'Chọn từ lịch',
                  isSelected: !isManualInput,
                  onTap: () => setState(() => isManualInput = false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ModeToggleButton(
                  icon: Icons.keyboard,
                  label: 'Nhập tay',
                  isSelected: isManualInput,
                  onTap: () => setState(() => isManualInput = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Nội dung theo chế độ
          if (isManualInput) _buildManualInput() else _buildPickerInput(),

          // Thông báo lỗi
          if (errorMessage != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Color(0xFFF04438), size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(errorMessage!, style: const TextStyle(color: Color(0xFFF04438), fontSize: 14))),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Nút Hủy / Xác nhận
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.redError),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Get.back(),
                  child: Text(
                    'Hủy',
                    style: TextStyles.caption.copyWith(color: AppColors.redError, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (isManualInput) _validateManualInput();
                    if (errorMessage == null && _validateDateTime(combinedDateTime)) {
                      Get.back(result: combinedDateTime);
                    }
                  },
                  child: Text(
                    'Xác nhận',
                    style: TextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20),
        ],
      ),
    );
  }

  Widget _buildPickerInput() {
    return Column(
      children: [
        // Ngày - Nhấn để mở lịch Việt Nam
        InkWell(
          onTap: _showVietnameseCalendar,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ngày', style: TextStyle(fontSize: 12, color: Color(0xFF666666))),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('EEEE, dd \'tháng\' MM, yyyy', 'vi').format(selectedDate),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Giờ
        InkWell(
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: selectedTime,
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
                  child: MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
                );
              },
            );
            if (picked != null) {
              setState(() {
                selectedTime = picked;
                _updateControllers();
                _validateDateTime(combinedDateTime);
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Giờ', style: TextStyle(fontSize: 12, color: Color(0xFF666666))),
                      const SizedBox(height: 4),
                      Text(
                        '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ngày', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF344054))),
        const SizedBox(height: 8),
        TextField(
          controller: dateController,
          readOnly: true,
          onTap: _showVietnameseCalendar,
          decoration: InputDecoration(
            hintText: 'dd/mm/yyyy',
            prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Giờ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF344054))),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: hourController,
                focusNode: hourFocus,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 2,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, _TimeInputFormatter(maxValue: 23)],
                onChanged: (v) {
                  if (v.length == 2) minuteFocus.requestFocus();
                  _validateManualInput();
                },
                decoration: InputDecoration(
                  hintText: 'HH',
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(':', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: TextField(
                controller: minuteController,
                focusNode: minuteFocus,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 2,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, _TimeInputFormatter(maxValue: 59)],
                onChanged: (_) => _validateManualInput(),
                decoration: InputDecoration(
                  hintText: 'MM',
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            '05:00',
            '06:00',
            '07:00',
            '08:00',
            '09:00',
            '12:00',
            '13:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
            '18:00',
            '19:00',
            '20:00',
            '21:00',
          ]
              .map(
                (time) => _QuickTimeButton(
                  label: time,
                  onTap: () {
                    final parts = time.split(':');
                    setState(() {
                      selectedTime = TimeOfDay(
                        hour: int.parse(parts[0]),
                        minute: int.parse(parts[1]),
                      );
                      _updateControllers();
                      _validateDateTime(combinedDateTime);
                    });
                  },
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

// ========== LỊCH VIỆT NAM ĐẸP (CUSTOM BOTTOMSHEET) ==========
class VietnameseCalendarPicker extends StatefulWidget {
  final DateTime initialDate;
  final DateTime minDate;
  final DateTime maxDate;

  const VietnameseCalendarPicker({
    super.key,
    required this.initialDate,
    required this.minDate,
    required this.maxDate,
  });

  @override
  State<VietnameseCalendarPicker> createState() => _VietnameseCalendarPickerState();
}

class _VietnameseCalendarPickerState extends State<VietnameseCalendarPicker> {
  late DateTime displayedMonth; // Tháng đang hiển thị
  late DateTime selectedDate;

  // Thứ tiếng Việt: T2 → CN (Chủ Nhật ở cuối)
  static const List<String> weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate;
    displayedMonth = DateTime(selectedDate.year, selectedDate.month);
  }

  void _previousMonth() {
    setState(() {
      displayedMonth = DateTime(displayedMonth.year, displayedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      displayedMonth = DateTime(displayedMonth.year, displayedMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(displayedMonth.year, displayedMonth.month);
    final firstDayOfMonth = DateTime(displayedMonth.year, displayedMonth.month, 1);

    // Dart: thứ Hai = 1, Chủ Nhật = 7
    // → Ta cần offset để ngày 1 rơi đúng vào cột thứ Hai
    int weekdayOfFirstDay = firstDayOfMonth.weekday; // 1 = T2, 7 = CN
    int emptyCellsBefore = (weekdayOfFirstDay == 7) ? 6 : weekdayOfFirstDay - 1;
    // Nếu ngày 1 là Chủ Nhật → để ở cuối tuần trước → emptyCellsBefore = 6 (cột T2 đến T7)

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header: Tháng năm + nút prev/next
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(onPressed: _previousMonth, icon: const Icon(Icons.chevron_left, size: 28)),
                Text(
                  DateFormat('MMMM yyyy', 'vi_VN').format(displayedMonth).replaceFirstMapped(
                        RegExp(r'^(\w)'),
                        (m) => m.group(0)!.toUpperCase(),
                      ),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                IconButton(onPressed: _nextMonth, icon: const Icon(Icons.chevron_right, size: 28)),
              ],
            ),
          ),

          // Thứ trong tuần
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: weekdays
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: day == 'CN' ? Colors.red : const Color(0xFF374151),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          // Các ngày trong tháng
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.9,
            ),
            itemCount: daysInMonth + emptyCellsBefore,
            itemBuilder: (context, index) {
              if (index < emptyCellsBefore) {
                return const SizedBox.shrink(); // ô trống đầu tháng
              }

              final day = index - emptyCellsBefore + 1;
              final date = DateTime(displayedMonth.year, displayedMonth.month, day);

              final isSelected = DateUtils.isSameDay(date, selectedDate);
              final isToday = DateUtils.isSameDay(date, DateTime.now());
              final isOutOfRange = date.isBefore(widget.minDate) || date.isAfter(widget.maxDate);

              return GestureDetector(
                onTap: isOutOfRange
                    ? null
                    : () {
                        setState(() => selectedDate = date);
                        Get.back(result: date);
                      },
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: isToday && !isSelected ? Border.all(color: AppColors.primary, width: 1.5) : null,
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isOutOfRange
                            ? Colors.grey[400]
                            : isSelected
                                ? Colors.white
                                : (date.weekday == DateTime.sunday ? Colors.red : Colors.black87),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Các widget phụ giữ nguyên
class _ModeToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeToggleButton({required this.icon, required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: isSelected ? AppColors.primary : Colors.grey[600]),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTimeButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickTimeButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _TimeInputFormatter extends TextInputFormatter {
  final int maxValue;
  _TimeInputFormatter({required this.maxValue});

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;
    final value = int.tryParse(newValue.text);
    if (value == null || value > maxValue) return oldValue;
    return newValue;
  }
}
