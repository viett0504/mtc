import 'dart:async';
import 'package:base_getx/common/widget/hide_key_board_on_tap.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/proposed_shift/proposed_shift_model.dart';
import 'package:base_getx/core/models/proposed_shift/shift.dart' show Shift;
import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/presentation/change_shifts/layouts/change_shifts_add_controller.dart';
import 'package:base_getx/presentation/overtime/approve_select/approve_selector_widget.dart';
import 'package:base_getx/presentation/overtime/approve_select/approver_selector_controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChangeShiftsAddPage extends StatefulWidget {
  final List<ShiftOptionModel>? listOptionModel;

  const ChangeShiftsAddPage({super.key, this.listOptionModel});

  @override
  State<ChangeShiftsAddPage> createState() => _ChangeShiftsAddPageState();
}

class _ChangeShiftsAddPageState extends State<ChangeShiftsAddPage> {
  // --- Constants (Hằng số chuỗi ký tự) ---
  // Tiêu đề App Bar và các tiêu đề trường
  static const String _appBarTitle = 'Tạo đề nghị đổi ca';
  static const String _fullNameTitle = 'Người yêu cầu';
  static const String _requestTypeTitle = 'Loại yêu cầu';
  static const String _requestDateTitle = 'Ngày yêu cầu';
  static const String _originalShiftDateTitle = 'Ngày xin đổi ca';
  static const String _originalShiftTitle = 'Ca làm ban đầu';
  static const String _swapPartnerTitle = 'Người đổi ca';
  static const String _proposedShiftDateTitle = 'Ngày đề xuất đổi ca';
  static const String _proposedShiftTitle = 'Ca làm đề xuất';
  static const String _reasonTitle = 'Lý do';
  static const String _approverTitle = 'Phê duyệt';

  // Các nhãn và gợi ý (Hints, Labels)
  static const String _dateHintText = 'yyyy-MM-dd';
  static const String _shiftHintText = 'Ca làm';
  static const String _reasonHintText = 'Nhập lý do';
  static const String _swapPartnerHintText = 'Chọn người đổi ca';
  static const String _searchApproverLabel = 'Tìm kiếm người phê duyệt';
  static const String _searchEmployeeDialogTitle = 'Tìm kiếm nhân viên';
  static const String _searchEmployeeTextFieldLabel = 'Nhập tên hoặc mã';
  static const String _notFoundText = 'Không tìm thấy';

  // Các nút (Buttons)
  static const String _cancelButtonText = 'Hủy';
  static const String _saveButtonText = 'Lưu';
  static const String _closeButtonText = 'Đóng';

  // Thông báo lỗi (Validators)
  static const String _validationChooseDate = 'Vui lòng chọn ngày';
  static const String _validationChooseRequestType = 'Vui lòng chọn loại yêu cầu';
  static const String _validationChooseShift = 'Vui lòng chọn ca';
  static const String _validationChooseSwapPartner = 'Vui lòng chọn người đổi ca';
  static const String _validationEnterReason = 'Vui lòng nhập lý do';

  // --- Controllers ---
  final ChangeShiftsAddController controller = Get.put(ChangeShiftsAddController());
  late final ApproverSelectorController approveController;

  @override
  void initState() {
    super.initState();
    approveController = Get.put(
      ApproverSelectorController(
        selectedUser: controller.selectedApprover,
        tag: 'ChangeShiftApprover',
        applyToAll: true,
      ),
      tag: 'unique_change_shift_approver_selector',
    );
  }

  // --- Helper Widgets ---

  Widget _buildRequiredTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        text: TextSpan(
          text: title,
          style: TextStyles.caption.copyWith(color: const Color(0xFF455565)),
          children: [
            TextSpan(
              text: ' *',
              style: TextStyles.caption.copyWith(color: AppColors.redError),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePickerField(
    TextEditingController dateController,
  ) {
    return InputTextField(
      controller: dateController,
      hintText: _dateHintText,
      readOnly: true,
      filled: true,
      filledColor: Colors.white,
      suffixIcon: const Icon(Icons.calendar_month, color: Color(0xFF8d2929), size: 20),
      onTap: () async {
        final dateTime = await CustomDialog.showDatePickerDialog(
          context,
          initialDate: DateTime.now(),
        );
        if (dateTime != null) {
          dateController.text = DateFormat(_dateHintText).format(dateTime);
        }
      },
      validator: (text) => (text == null || text.isEmpty) ? _validationChooseDate : null,
    );
  }

  Widget _buildRequestTypeDropdown() {
    return Obx(
      () => DropdownButtonFormField<ShiftOptionModel>(
        value: controller.selectedRequestType.value,
        items: controller.listOptionModel
            .map(
              (item) => DropdownMenuItem<ShiftOptionModel>(
                value: item,
                child: Text(item.value),
              ),
            )
            .toList(),
        onChanged: (val) {
          if (val != null) {
            controller.selectedRequestType.value = val;
          }
        },
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEAECF0)),
          ),
        ),
        validator: (val) => val == null ? _validationChooseRequestType : null,
      ),
    );
  }

  Widget _buildShiftDropdownField({
    required RxList<Shift> items,
    required Rxn<int> selectedValue,
    required void Function(int?)? onChanged,
    required RxBool isLoading,
  }) {
    return Obx(() {
      if (isLoading.value) {
        return const Center(child: CircularProgressIndicator(strokeWidth: 2.0));
      }
      return DropdownButtonFormField<int>(
        value: selectedValue.value,
        isExpanded: true,
        hint: Text(
          _shiftHintText,
          style: TextStyles.bodyText.copyWith(color: Colors.grey),
        ),
        items: items.map((shift) {
          return DropdownMenuItem<int>(
            value: shift.id,
            child: Text(shift.name, overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: items.isEmpty ? null : onChanged,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEAECF0), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF8d2929), width: 1.5),
          ),
        ),
        validator: (val) => val == null ? _validationChooseShift : null,
      );
    });
  }

  void _showUserSearchDialog() {
    final searchController = TextEditingController();
    final RxList<User> searchResults = <User>[].obs;
    final RxBool isSearching = false.obs;
    Timer? debouncer;

    void onSearchChanged(String query) {
      if (debouncer?.isActive ?? false) debouncer!.cancel();
      debouncer = Timer(const Duration(milliseconds: 500), () async {
        isSearching.value = true;
        searchResults.assignAll(await controller.searchEmployees(query));
        isSearching.value = false;
      });
    }

    Get.dialog(
      AlertDialog(
        title: const Text(_searchEmployeeDialogTitle),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: Column(
            children: [
              TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: const InputDecoration(
                  labelText: _searchEmployeeTextFieldLabel,
                  suffixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Obx(() {
                  if (isSearching.value) return const Center(child: CircularProgressIndicator());
                  if (searchResults.isEmpty && searchController.text.isNotEmpty) {
                    return const Center(child: Text(_notFoundText));
                  }
                  return ListView.builder(
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final user = searchResults[index];
                      return ListTile(
                        title: Text(user.name),
                        subtitle: Text("Mã: ${user.code ?? 'N/A'}"),
                        onTap: () => controller.selectSwapPartner(user),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text(_closeButtonText)),
        ],
      ),
    );
  }

  // --- Build Method ---

  @override
  Widget build(BuildContext context) {
    return HideKeyboardWidget(
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: const CustomAppBar(_appBarTitle),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Người yêu cầu
                _buildRequiredTitle(_fullNameTitle),
                InputTextField(
                  controller: controller.textFullNameController,
                  readOnly: true,
                  filled: true,
                  filledColor: const Color(0xFFE8E8E8),
                ),
                const SizedBox(height: 16),

                // Loại yêu cầu
                _buildRequiredTitle(_requestTypeTitle),
                _buildRequestTypeDropdown(),
                const SizedBox(height: 16),

                // Ngày yêu cầu
                _buildRequiredTitle(_requestDateTitle),
                InputTextField(
                  controller: controller.requestDateController,
                  readOnly: true,
                  filled: true,
                  filledColor: const Color(0xFFE8E8E8),
                ),
                const SizedBox(height: 16),

                // Ngày xin đổi ca & Ca làm ban đầu
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRequiredTitle(_originalShiftDateTitle),
                          _buildDatePickerField(
                            controller.originalShiftDateController,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRequiredTitle(_proposedShiftDateTitle),
                          _buildDatePickerField(
                            controller.proposedShiftDateController,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Người đổi ca (Chỉ hiển thị khi là đổi ca)
                Obx(() {
                  if (controller.isExchangeShift) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRequiredTitle(_swapPartnerTitle),
                          InputTextField(
                            controller: controller.swapPartnerController,
                            readOnly: true,
                            filled: true,
                            filledColor: Colors.white,
                            hintText: _swapPartnerHintText,
                            suffixIcon: const Icon(
                              Icons.search,
                              color: Color(0xFF98A2B3),
                              size: 20,
                            ),
                            onTap: _showUserSearchDialog,
                            validator: (text) {
                              if (text == null || text.isEmpty) return _validationChooseSwapPartner;
                              return null;
                            },
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),

                // Ngày đề xuất đổi ca & Ca làm đề xuất
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRequiredTitle(_originalShiftTitle),
                          _buildShiftDropdownField(
                            items: controller.originalShifts,
                            selectedValue: controller.selectedOriginalShiftId,
                            onChanged: (val) => controller.selectedOriginalShiftId.value = val,
                            isLoading: controller.isLoadingOriginalShifts,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRequiredTitle(_proposedShiftTitle),
                          _buildShiftDropdownField(
                            items: controller.proposedShifts,
                            selectedValue: controller.selectedProposedShiftId,
                            onChanged: (val) => controller.selectedProposedShiftId.value = val,
                            isLoading: controller.isLoadingProposedShifts,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Lý do
                _buildRequiredTitle(_reasonTitle),
                InputTextField(
                  controller: controller.reasonController,
                  hintText: _reasonHintText,
                  minLine: 4,
                  filled: true,
                  filledColor: Colors.white,
                  validator: (text) => (text == null || text.isEmpty) ? _validationEnterReason : null,
                ),
                const SizedBox(height: 16),

                // Phê duyệt
                _buildRequiredTitle(_approverTitle),
                ApproveSelectorWidget(
                  controller: approveController,
                  selectedUser: controller.selectedApprover,
                  label: _searchApproverLabel,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        // Bottom Navigation Bar
        bottomNavigationBar: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD0D5DD)),
                  ),
                  child: const Text(_cancelButtonText),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: controller.saveChangeShiftRequest,
                  child: const Text(_saveButtonText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
