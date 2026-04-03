import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class TimePickerFieldWheel extends StatelessWidget {
  final String label;
  final TimeOfDay? value;
  final String hintText;
  final bool enabled;

  /// Bước phút (1, 5, 10, 15...)
  final int minuteInterval;

  /// Nếu true: mỗi lần mở picker đều bắt đầu 00:00
  /// Nếu false: mở lại theo value hiện tại
  final bool alwaysStartFromZero;

  /// Text trên header
  final String sheetTitle;

  final ValueChanged<TimeOfDay> onChanged;

  const TimePickerFieldWheel({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hintText = 'hh:mm',
    this.enabled = true,
    this.minuteInterval = 1,
    this.alwaysStartFromZero = true,
    this.sheetTitle = 'Chọn thời lượng',
  }) : assert(minuteInterval > 0 && minuteInterval <= 30);

  String _two(int x) => x.toString().padLeft(2, '0');
  String _fmt(TimeOfDay? t) => t == null ? '' : '${_two(t.hour)}:${_two(t.minute)}';

  @override
  Widget build(BuildContext context) {
    final text = _fmt(value);
    final isPlaceholder = text.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        InkWell(
          onTap: enabled
              ? () async {
            final res = await _showWheelPicker(context);
            if (res != null) onChanged(res);
          }
              : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: enabled ? Colors.white : const Color(0xFFEFEFEF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xffebebeb)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isPlaceholder ? hintText : text,
                    style: TextStyle(
                      color: isPlaceholder ? Colors.grey : Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(Icons.access_time, color: Color(0xFF8D2929)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<TimeOfDay?> _showWheelPicker(BuildContext context) async {
    // phút theo interval
    final minutes = List<int>.generate(60 ~/ minuteInterval, (i) => i * minuteInterval);

    // init
    final initHour = alwaysStartFromZero ? 0 : (value?.hour ?? 0);
    final initMinute = alwaysStartFromZero ? 0 : _snapMinute(value?.minute ?? 0);
    final initMinuteIndex = minutes.indexOf(initMinute).clamp(0, minutes.length - 1);

    int selectedHour = initHour;
    int selectedMinute = minutes[initMinuteIndex];

    final hourCtrl = FixedExtentScrollController(initialItem: initHour);
    final minuteCtrl = FixedExtentScrollController(initialItem: initMinuteIndex);

    final radius = const Radius.circular(18);

    return showModalBottomSheet<TimeOfDay>(
      context: context,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: radius),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 20,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),

                // Drag handle
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),

                const SizedBox(height: 8),

                // Header pro
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, null),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF6B7280),
                        ),
                        child: const Text('Hủy'),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            sheetTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                            TimeOfDay(hour: selectedHour, minute: selectedMinute),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF8D2929),
                        ),
                        child: const Text(
                          'Chọn',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                // Picker with highlight band
                SizedBox(
                  height: 240,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // vùng highlight
                      Positioned(
                        left: 16,
                        right: 16,
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: _WheelColumn(
                              controller: hourCtrl,
                              itemCount: 24,
                              itemBuilder: (i) => '${_two(i)}',
                              onChanged: (i) => selectedHour = i,
                            ),
                          ),
                          Expanded(
                            child: _WheelList(
                              controller: minuteCtrl,
                              items: minutes,
                              itemBuilder: (m) => '${_two(m)} ',
                              onChanged: (idx) => selectedMinute = minutes[idx],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  int _snapMinute(int m) {
    if (minuteInterval <= 1) return m.clamp(0, 59);
    final snapped = (m / minuteInterval).round() * minuteInterval;
    if (snapped >= 60) return 0;
    return snapped.clamp(0, 59);
  }
}

/// Cột wheel đơn giản theo index (0..itemCount-1)
class _WheelColumn extends StatelessWidget {
  final FixedExtentScrollController controller;
  final int itemCount;
  final String Function(int index) itemBuilder;
  final ValueChanged<int> onChanged;

  const _WheelColumn({
    required this.controller,
    required this.itemCount,
    required this.itemBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoPicker(
      scrollController: controller,
      itemExtent: 44,
      useMagnifier: true,
      magnification: 1.03,
      squeeze: 1.15,
      onSelectedItemChanged: onChanged,
      children: List.generate(itemCount, (i) {
        return Center(
          child: Text(
            itemBuilder(i),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
        );
      }),
    );
  }
}

/// Cột wheel theo list item (minutes)
class _WheelList extends StatelessWidget {
  final FixedExtentScrollController controller;
  final List<int> items;
  final String Function(int item) itemBuilder;
  final ValueChanged<int> onChanged;

  const _WheelList({
    required this.controller,
    required this.items,
    required this.itemBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoPicker(
      scrollController: controller,
      itemExtent: 44,
      useMagnifier: true,
      magnification: 1.03,
      squeeze: 1.15,
      onSelectedItemChanged: onChanged,
      children: items.map((m) {
        return Center(
          child: Text(
            itemBuilder(m),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
        );
      }).toList(),
    );
  }
}