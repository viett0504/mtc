import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimePickerBottomSheet {
  static Future<DateTime?> show(
    BuildContext context, {
    required String title,
    DateTime? initialDateTime,
  }) async {
    DateTime selectedDate = initialDateTime ??
        DateTime.now().copyWith(
          hour: 24,
          minute: 0,
          second: 0,
          millisecond: 0,
        );
    int initialDateIndex =
        _availableDates.indexWhere((d) => DateUtils.isSameDay(d, selectedDate));
    int initialTimeIndex = _availableHours.indexWhere(
        (t) => t.hour == selectedDate.hour && t.minute == selectedDate.minute);

    FixedExtentScrollController dateController = FixedExtentScrollController(
      initialItem: initialDateIndex < 0 ? 0 : initialDateIndex,
    );
    FixedExtentScrollController timeController = FixedExtentScrollController(
      initialItem: initialTimeIndex < 0 ? 0 : initialTimeIndex,
    );

    return await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.only(
                  top: 16, left: 16, right: 16, bottom: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 160,
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (_) {
                              setModalState(() {});
                              return false;
                            },
                            child: ListWheelScrollView.useDelegate(
                              controller: dateController,
                              itemExtent: 40,
                              perspective: 0.005,
                              physics: const FixedExtentScrollPhysics(),
                              onSelectedItemChanged: (index) {
                                setModalState(() {});
                                selectedDate = DateTime(
                                  _availableDates[index].year,
                                  _availableDates[index].month,
                                  _availableDates[index].day,
                                  selectedDate.hour,
                                  selectedDate.minute,
                                );
                              },
                              childDelegate: ListWheelChildBuilderDelegate(
                                builder: (context, index) {
                                  if (index >= _availableDates.length)
                                    return null;
                                  final date = _availableDates[index];
                                  final isToday =
                                      DateUtils.isSameDay(date, DateTime.now());
                                  final isSelected =
                                      dateController.selectedItem == index;
                                  return Center(
                                    child: Text(
                                      isToday
                                          ? 'Hôm nay'
                                          : DateFormat('dd/MM/yyyy')
                                              .format(date),
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: isSelected
                                            ? const Color(0xFF933636)
                                            : Colors.black,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  );
                                },
                                childCount: _availableDates.length,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 160,
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (_) {
                              setModalState(() {});
                              return false;
                            },
                            child: ListWheelScrollView.useDelegate(
                              controller: timeController,
                              itemExtent: 40,
                              perspective: 0.005,
                              physics: const FixedExtentScrollPhysics(),
                              onSelectedItemChanged: (index) {
                                setModalState(() {});
                                selectedDate = DateTime(
                                  selectedDate.year,
                                  selectedDate.month,
                                  selectedDate.day,
                                  _availableHours[index].hour,
                                  _availableHours[index].minute,
                                );
                              },
                              childDelegate: ListWheelChildBuilderDelegate(
                                builder: (context, index) {
                                  if (index >= _availableHours.length)
                                    return null;
                                  final time = _availableHours[index];
                                  final isSelected =
                                      timeController.selectedItem == index;
                                  return Center(
                                    child: Text(
                                      DateFormat('HH:mm').format(time),
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: isSelected
                                            ? const Color(0xFF933636)
                                            : Colors.black,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  );
                                },
                                childCount: _availableHours.length,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, selectedDate),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF933636),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Xác nhận'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static final List<DateTime> _availableDates = List.generate(3650, (index) {
    return DateTime.now().add(Duration(days: index));
  });

  static final List<DateTime> _availableHours = List.generate(48, (index) {
    final hour = index ~/ 2;
    final minute = (index % 2) * 30;
    return DateTime(0, 1, 1, hour, minute);
  });
}
