import 'package:base_getx/core/models/work_management/project_filtter_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/common/widget/common_date_range_picker_widget.dart';
import 'package:base_getx/core/models/work_management/detail_task_model.dart';

class FilterBottomSheet extends StatefulWidget {
  final ProjectFilterModel? filterModel;

  const FilterBottomSheet({super.key, this.filterModel});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  DateTime startDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime endDate = DateTime.now().add(const Duration(days: 30));
  late List<MucDoModel> priorityOptions;
  late MucDoModel selectedPriorityModel;

  final List<String> statuses = [
    'Tất cả',
    'Nhận thông tin khách mua trạm sạc',
    'Lên hợp đồng và đề nghị cọc',
    'Khảo sát lên layout',
    'Lên bản vẽ chi tiết',
  ];
  String selectedStatus = 'Tất cả';

  @override
  void initState() {
    super.initState();
    // Khởi tạo danh sách mức độ ưu tiên
    priorityOptions = [
      MucDoModel(keyMucDo: null, valueMucDo: 'Tất cả'),
      ...?widget.filterModel?.mucDoSelection,
    ];
    selectedPriorityModel = priorityOptions.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6f8),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Bộ lọc',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CommonDateRangePicker(
              initialStartDate: startDate,
              initialEndDate: endDate,
              onDateChanged: (start, end) {
                setState(() {
                  startDate = start;
                  endDate = end;
                });
              },
            ),
            const SizedBox(height: 16),
            _buildDropdownModel<MucDoModel>(
              label: 'Mức độ ưu tiên',
              selected: selectedPriorityModel,
              items: priorityOptions,
              itemLabelBuilder: (e) => e.valueMucDo ?? '',
              onChanged: (val) {
                if (val != null) setState(() => selectedPriorityModel = val);
              },
            ),
            // _buildDropdown<String>(
            //   label: 'Trạng thái',
            //   selected: selectedStatus,
            //   items: statuses,
            //   onChanged: (val) {
            //     if (val != null) setState(() => selectedStatus = val);
            //   },
            // ),
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    startDate =
                        DateTime.now().subtract(const Duration(days: 7));
                    endDate = DateTime.now().add(const Duration(days: 30));
                    selectedPriorityModel = priorityOptions.first;
                    selectedStatus = 'Tất cả';
                  });
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFA13636)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Đặt lại',
                    style: TextStyle(color: Color(0xFFA13636))),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final selectedKey = selectedPriorityModel.keyMucDo;
                  final start = startDate;
                  final end = endDate;
                  final status =
                      selectedStatus != 'Tất cả' ? selectedStatus : null;

                  final result = {
                    'startDate': start,
                    'endDate': end,
                    'priority': selectedKey, // null nếu là "Tất cả"
                    'status': status, // null nếu là "Tất cả"
                  };

                  Get.back(result: result);
                },
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: const Color(0xFFA13636),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Áp dụng'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T selected,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: Colors.black87)),
        const SizedBox(height: 6),
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              isExpanded: true,
              value: selected,
              items: items
                  .map((e) =>
                      DropdownMenuItem(value: e, child: Text(e.toString())))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownModel<T>({
    required String label,
    required T selected,
    required List<T> items,
    required String Function(T) itemLabelBuilder,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: Colors.black87)),
        const SizedBox(height: 6),
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              isExpanded: true,
              value: selected,
              items: items
                  .map((e) => DropdownMenuItem(
                      value: e, child: Text(itemLabelBuilder(e))))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
