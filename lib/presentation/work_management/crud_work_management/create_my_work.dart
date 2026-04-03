import 'package:base_getx/common/widget/bottom_sheet_date_time_picker_widget.dart';
import 'package:base_getx/common/widget/multiline_box.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/work_management/detail_task_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/presentation/work_management/crud_work_management/create_my_work_controller.dart';
import 'package:base_getx/presentation/work_management/crud_work_management/view/priority_dropdown.dart';
import 'package:base_getx/presentation/work_management/crud_work_management/view/search_user_widget.dart';
import 'package:base_getx/presentation/work_management/crud_work_management/view/search_partner_widget.dart';
import 'package:base_getx/presentation/work_management/crud_work_management/view/status_dropdown.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class CreateMyWorkPage extends StatefulWidget {
  final ProjectTaskRequestModel? model;
  final DetailTaskModel? detailTask;

  const CreateMyWorkPage({super.key, this.model, this.detailTask});

  @override
  State<CreateMyWorkPage> createState() => _CreateMyWorkPageState();
}

class _CreateMyWorkPageState extends State<CreateMyWorkPage> {
  late final CreateMyWorkController _controller;
  bool _hasShownDeadlineError = false;

  @override
  void initState() {
    super.initState();
    _controller = CreateMyWorkController(requestModel: widget.model!)..onInit();
    if (widget.detailTask != null) {
      _controller.populateFromDetail(widget.detailTask!);
    }
  }

  @override
  void dispose() {
    _controller.onDispose();
    super.dispose();
  }

  Future<bool> _showCancelConfirmationDialog(BuildContext context) async {
    if (!_controller.hasChanges()) {
      return true;
    }

    return await CustomDialog.showAlertDialog<bool>(
          context,
          title: 'Xác nhận hủy',
          content: 'Bạn có chắc muốn hủy bỏ các thay đổi?',
          negativeText: 'Đóng',
          positiveText: 'Đồng ý',
          styleNegative: TextStyles.caption.copyWith(color: Colors.black),
          stylePositive: TextStyles.caption.copyWith(color: AppColors.primary),
          negativeAction: () => Navigator.of(context).pop(false),
          positiveAction: () => Navigator.of(context).pop(true),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => await _showCancelConfirmationDialog(context),
      child: Scaffold(
        appBar: CustomAppBar(
          (widget.detailTask != null) ? 'Cập nhật công việc' : 'Thêm công việc',
          onPressedBack: () async {
            final shouldPop = await _showCancelConfirmationDialog(context);
            if (shouldPop) {
              Navigator.pop(context);
            }
          },
        ),
        backgroundColor: const Color(0xFFF6F7F9),
        body: SafeArea(
          child: GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            behavior: HitTestBehavior.opaque,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(
                          'Tên công việc',
                        ),
                        _inputField(
                          controller: _controller.taskNameController,
                          hint: 'Nhập tên công việc',
                          onChanged: _controller.validateForm,
                        ),
                        const SizedBox(height: 16),
                        _label('Dự án', isValid: false),
                        SizedBox(
                          width: double.infinity,
                          child: _disabledBox(widget.model?.projectName ?? '---'),
                        ),
                        const SizedBox(height: 16),
                        _label('Khách hàng', isValid: false),
                        SearchPartnerWidget(
                          model: widget.model,
                          selectedPartner: _controller.selectedPartner.value,
                          onPartnerSelected: (partner) {
                            _controller.selectedPartner.value = partner;
                            // _controller.validateForm();
                          },
                        ),
                        const SizedBox(height: 16),
                        _label('Người được phân công'),
                        SearchUserWidget(
                          model: widget.model,
                          selectedUsers: _controller.selectedUsers,
                          onUsersSelected: (users) {
                            _controller.selectedUsers.assignAll(users);
                            // _controller.validateForm();
                          },
                        ),
                        const SizedBox(height: 16),
                        _label('Ngày theo kế hoạch'),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () async {
                                  final result = await DateTimePickerBottomSheet.show(
                                    context,
                                    title: 'Chọn ngày và giờ bắt đầu',
                                    initialDateTime: _controller.startDate ??
                                        DateTime.now().copyWith(
                                          hour: 8,
                                          minute: 0,
                                          second: 0,
                                          millisecond: 0,
                                        ),
                                  );
                                  if (result != null) {
                                    setState(() {
                                      _controller.startDate = result;
                                      _controller.validateForm();
                                      if (_controller.deadline != null &&
                                          _controller.deadline!.isBefore(result) &&
                                          !_hasShownDeadlineError) {
                                        CustomSnackbar.showCustomSnackBar(
                                          context,
                                          'Hạn chót không được nhỏ hơn ngày bắt đầu',
                                          SnackbarType.error,
                                        );
                                        _hasShownDeadlineError = true;
                                      } else {
                                        _hasShownDeadlineError = false;
                                      }
                                    });
                                  }
                                },
                                child: _dateBox(
                                  _controller.startDate != null ? _formatDateTime(_controller.startDate!) : 'Bắt đầu',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                onTap: () async {
                                  final result = await DateTimePickerBottomSheet.show(
                                    context,
                                    title: 'Chọn ngày và giờ kết thúc',
                                    initialDateTime: _controller.endDate ??
                                        DateTime.now().copyWith(
                                          hour: 8,
                                          minute: 0,
                                          second: 0,
                                          millisecond: 0,
                                        ),
                                  );
                                  if (result != null) {
                                    setState(() {
                                      _controller.endDate = result;
                                      _controller.validateForm();
                                    });
                                  }
                                },
                                child: _dateBox(
                                  _controller.endDate != null ? _formatDateTime(_controller.endDate!) : 'Kết thúc',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  PriorityDropdown(
                                    value: _controller.selectedMucDo.value,
                                    onChanged: (value) {
                                      _controller.selectedMucDo.value = value;
                                      _controller.validateForm();
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Hạn chót'),
                                  InkWell(
                                    onTap: () async {
                                      final result = await DateTimePickerBottomSheet.show(
                                        context,
                                        title: 'Nhập Hạn chót',
                                        initialDateTime: _controller.deadline ??
                                            DateTime.now().copyWith(
                                              hour: 8,
                                              minute: 0,
                                              second: 0,
                                              millisecond: 0,
                                            ),
                                      );
                                      if (result != null) {
                                        setState(() {
                                          _controller.deadline = result;
                                          _controller.validateForm();
                                          if (_controller.startDate != null &&
                                              result.isBefore(
                                                _controller.startDate!,
                                              ) &&
                                              !_hasShownDeadlineError) {
                                            CustomSnackbar.showCustomSnackBar(
                                              context,
                                              'Hạn chót không được nhỏ hơn ngày bắt đầu',
                                              SnackbarType.error,
                                            );
                                            _hasShownDeadlineError = true;
                                          } else {
                                            _hasShownDeadlineError = false;
                                          }
                                        });
                                      }
                                    },
                                    child: _dateBox(
                                      _controller.deadline != null
                                          ? _formatDateTime(
                                              _controller.deadline!,
                                            )
                                          : 'Nhập Hạn chót',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Obx(
                          () => StatusDropdown(
                            selectedStatus: _controller.selectedStatus.value?.name,
                            statuses: widget.model?.status ?? [],
                            onChanged: (val) {
                              if (val != null) {
                                _controller.selectedStatus.value = val;
                                _controller.validateForm();
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        _label('Mô tả công việc'),
                        MultilineBox(
                          controller: _controller.descriptionController,
                          hintText: 'Nhập mô tả công việc',
                          maxLines: 5,
                          maxLength: 250,
                          onChanged: (value) => _controller.validateForm(),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final shouldCancel = await _showCancelConfirmationDialog(context);
                            if (shouldCancel) {
                              Navigator.pop(context);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFDC5B5B),
                            side: const BorderSide(color: Color(0xFFDC5B5B)),
                          ),
                          child: const Text('Hủy'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Obx(
                          () => FilledButton(
                            onPressed: _controller.isFormValid.value
                                ? () {
                                    if (widget.detailTask != null) {
                                      _controller.updateTask();
                                    } else {
                                      _controller.createMyWork(context);
                                    }
                                  }
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFDC5B5B),
                              disabledBackgroundColor: Colors.grey.shade300,
                            ),
                            child: const Text('Lưu'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/'
        '${dateTime.month.toString().padLeft(2, '0')}/'
        '${dateTime.year} '
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Widget _label(String text, {bool? isValid = true}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(
              width: 5,
            ),
            (isValid ?? false) ? const Text('*', style: TextStyle(color: Colors.red)) : const SizedBox(),
          ],
        ),
      );

  Widget _inputField({
    required TextEditingController controller,
    String? hint,
    required VoidCallback onChanged,
  }) {
    return TextField(
      controller: controller,
      onChanged: (val) => onChanged(),
      inputFormatters: [
        LengthLimitingTextInputFormatter(100),
      ],
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF933636), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  Widget _disabledBox(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text, style: const TextStyle(color: Colors.grey)),
      );

  Widget _dateBox(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: (label == 'Bắt đầu' || label == 'Kết thúc') ? Colors.grey : const Color(0xFF1E1E1E),
                fontWeight: FontWeight.w500,
              ),
            ),
            const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
          ],
        ),
      );
}
