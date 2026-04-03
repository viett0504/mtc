import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/widgets/date_time_picker.dart';
import 'package:base_getx/utils/widgets/date_time_picker_content.dart';
import 'package:base_getx/utils/widgets/month_picker.dart';
import 'package:base_getx/utils/widgets/table_calendar.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';

class CustomDialog {
  const CustomDialog(_);

  static Future<T?> showAlertDialog<T>(
    BuildContext context, {
    String title = '',
    String content = '',
    bool useRootNavigator = true,
    TextStyle? styleNegative,
    TextStyle? stylePositive,
    String negativeText = 'Huỷ',
    String positiveText = 'Xác nhận',
    Function()? negativeAction,
    Function()? positiveAction,
  }) =>
      showCupertinoDialog<T>(
        context: context,
        useRootNavigator: useRootNavigator,
        builder: (_) {
          return CupertinoAlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              CupertinoDialogAction(
                onPressed: negativeAction,
                child: Text(
                  negativeText,
                  style: styleNegative ?? TextStyles.caption.copyWith(color: Colors.black),
                ),
              ),
              CupertinoDialogAction(
                onPressed: positiveAction,
                child: Text(
                  positiveText,
                  style: stylePositive ?? TextStyles.caption.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          );
        },
      );

  static Future<String?> showInputDialog<T>(
    BuildContext context, {
    String title = '',
    String? content,
    String? hint,
    bool useRootNavigator = true,
    String negativeText = 'Huỷ',
    String positiveText = 'Xác nhận',
    TextStyle? styleNegative,
    TextStyle? stylePositive,
    bool canEmpty = true,
    bool obscureText = false,
    int? maxLine,
    Function()? negativeAction,
    Function(String)? positiveAction,
  }) =>
      showDialog<String>(
        context: context,
        useRootNavigator: useRootNavigator,
        barrierDismissible: true,
        builder: (_) {
          final inputController = TextEditingController(text: content);
          bool enable = canEmpty;
          return StatefulBuilder(
            builder: (context, setState) {
              return WillPopScope(
                onWillPop: () async {
                  FocusScope.of(context).unfocus();
                  await Future.delayed(const Duration(milliseconds: 100));
                  return true;
                },
                child: AlertDialog(
                  title: Text(title),
                  content: InputTextField(
                    controller: inputController,
                    hintText: hint,
                    maxLine: maxLine,
                    obscureText: obscureText,
                    autofocus: true,
                    onChange: (text) {
                      if (!canEmpty && text.isEmpty) {
                        setState(() {
                          enable = false;
                        });
                      } else {
                        setState(() {
                          enable = true;
                        });
                      }
                    },
                  ),
                  actions: [
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              Navigator.of(context).pop();
                            },
                            child: Text(
                              negativeText,
                              style: styleNegative ?? TextStyles.caption.copyWith(color: Colors.black),
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: AppColors.border,
                        ),
                        Expanded(
                          child: TextButton(
                            onPressed: enable
                                ? () {
                                    FocusScope.of(context).unfocus();
                                    positiveAction?.call(inputController.text);
                                    Navigator.of(context).pop(inputController.text);
                                  }
                                : null,
                            child: Text(
                              positiveText,
                              style: stylePositive ??
                                  TextStyles.caption.copyWith(
                                    color: enable ? AppColors.primary : AppColors.grayText,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      );

  static Future<DateTime?> showDatePickerDialog(
    BuildContext context, {
    String title = '',
    DateTime? initialDate,
    DateTime? lastDate,
    DateTime? firstDate,
    bool haveCancelBtn = true,
  }) =>
      showModalBottomSheet<DateTime?>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(16),
            topLeft: Radius.circular(16),
          ),
        ),
        isScrollControlled: true,
        builder: (_) {
          DateTime? selectedDate = initialDate ?? DateTime.now(); // Initialize with initialDate or current date
          return Wrap(
            children: [
              ...title == ''
                  ? [Container()]
                  : [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              title,
                              style: TextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              onPressed: () => Get.back(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        height: 1,
                        color: AppColors.border,
                      ),
                    ],
              StatefulBuilder(
                builder: (context, stateSetter) {
                  return CustomCalendar(
                    firstDay: firstDate ?? DateTime(2000),
                    lastDay: lastDate ?? DateTime(2100),
                    selectedDay: selectedDate,
                    focusedDay: selectedDate ?? DateTime.now(),
                    onDaySelected: (select, focus) {
                      stateSetter(() {
                        selectedDate = select;
                      });
                    },
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (_, date, event) {
                        return Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 2,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: (selectedDate?.isSameDate(date) ?? false) ? AppColors.primary : null,
                          ),
                          child: Text(
                            date.day.toString(),
                            style: TextStyles.caption.copyWith(
                              color: (selectedDate?.isSameDate(date) ?? false) ? Colors.white : AppColors.darkText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                      todayBuilder: (_, today, focusedDay) {
                        return Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 2,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primary),
                            color: (selectedDate?.isSameDate(today) ?? false) ? AppColors.primary : null,
                          ),
                          child: Text(
                            today.day.toString(),
                            style: TextStyles.caption.copyWith(
                              color: (selectedDate?.isSameDate(today) ?? false) ? Colors.white : AppColors.darkText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              Container(
                width: double.infinity,
                height: 1,
                color: AppColors.border,
              ),
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    if (haveCancelBtn) ...[
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.redError,
                            ),
                          ),
                          onPressed: () => Get.back(),
                          child: const Text('Huỷ'),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 48,
                        color: AppColors.border,
                      ),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Get.back(result: selectedDate),
                        child: const Text('Xác nhận'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );

  static Future<DateTime?> showDateTimePicker(
    //============================================================>
    BuildContext context, {
    String? title,
    DateTime? minDate,
    DateTime? maxDate,
    int intervalMinute = 1,
    DateTime? initDate,
  }) =>
      showModalBottomSheet<DateTime>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) {
          DateTime? dateTime = initDate;
          TimeOfDay? timeOfDay = initDate != null ? TimeOfDay(hour: initDate.hour, minute: initDate.minute) : null;
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title ?? '',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CustomDateTimePicker(
                  minDate: minDate,
                  maxDate: maxDate,
                  intervalMinute: intervalMinute,
                  initDate: initDate,
                  initTime: timeOfDay,
                  dateListener: (date) => dateTime = date,
                  timeListener: (time) => timeOfDay = time,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.redError,
                            ),
                          ),
                          onPressed: () => Get.back(),
                          child: const Text('Huỷ'),
                        ),
                      ),
                      Container(
                        width: 16,
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final selectedDate = dateTime ?? minDate ?? maxDate ?? DateTime.now();
                            final result = selectedDate.copyWith(
                              hour: timeOfDay?.hour ?? 0,
                              minute: timeOfDay?.minute ?? 0,
                              second: 0,
                              millisecond: 0,
                              microsecond: 0,
                            );
                            Get.back(result: result);
                          },
                          child: const Text('Xác nhận'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );

  static Future<DateTime?> showTimePickerDialog(
    BuildContext context, {
    String? title,
    DateTime? initDate,
  }) =>
      showModalBottomSheet<DateTime>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) {
          DateTime? dateTime = initDate;
          return Container(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    initialDateTime: dateTime,
                    use24hFormat: true,
                    onDateTimeChanged: (DateTime newDate) {
                      dateTime = newDate;
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.redError,
                            ),
                          ),
                          onPressed: () => Get.back(),
                          child: const Text('Huỷ'),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 48,
                        color: AppColors.border,
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            Get.back(result: dateTime);
                          },
                          child: const Text('Xác nhận'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );

  static Future<DateTime?> showMonthPickerDialog(
    BuildContext context, {
    DateTime? initDateTime,
  }) =>
      showModalBottomSheet<DateTime?>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        isScrollControlled: false,
        builder: (_) {
          DateTime? selectDate = initDateTime;
          return Container(
            height: 390,
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: MonthPicker(
                    initDateTime: selectDate,
                    onMonthChange: (dateTime) {
                      selectDate = dateTime;
                    },
                  ),
                ),
                const Divider(
                  color: Color(0xffF4F4F5),
                  height: 10,
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.redError,
                            ),
                          ),
                          onPressed: () => Get.back(),
                          child: const Text('Huỷ'),
                        ),
                      ),
                      const SizedBox(
                        width: 16,
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            Get.back(result: selectDate);
                          },
                          child: const Text('Xác nhận'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );

  static void showMustChangePasswordDialog({
    required BuildContext context,
    required String dateLockAccount,
  }) =>
      showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(Assets.images.icons.icError.path),
                  const SizedBox(
                    height: 4,
                  ),
                  Text(
                    "Bạn vui lòng đổi tài khoản trước ngày $dateLockAccount để tiếp tục sử dụng dịch vụ. Sau thời gian này, tài khoản chưa đổi mật khẩu sẽ bị khóa để đảm bảo an toàn.",
                    style: TextStyles.title,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Flexible(
                        flex: 1,
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: const Color(0xFFA13636),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: const BorderSide(
                                  color: Color(0xFFA13636),
                                ),
                              ),
                            ),
                            child: const Text('Để sau'),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 12,
                      ),
                      Flexible(
                        flex: 1,
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              Get.toNamed(Routes.changePassword);
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: const Color(0xFFA13636),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text('Thay đổi ngay'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );

  static Future<DateTime?> showDateTimePickerLeavePage(
    BuildContext context, {
    String? title,
    DateTime? minDate,
    DateTime? maxDate,
    int intervalMinute = 15,
    DateTime? initDate,
  }) {
    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DateTimePickerContent(
          title: title,
          minDate: minDate,
          maxDate: maxDate,
          intervalMinute: intervalMinute,
          initDate: initDate,
        );
      },
    );
  }
}
