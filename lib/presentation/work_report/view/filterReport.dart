import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/presentation/work_report/widget/TimeFilter.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';

class FilterReport extends StatefulWidget {
  const FilterReport({super.key});

  @override
  State<FilterReport> createState() => _FilterReportState();
}

class _FilterReportState extends State<FilterReport> {
  final List<Map<String, dynamic>> projectList = [
    {'label': 'Tất cả', 'checked': true},
    {'label': 'Trụm sạc', 'checked': false},
    {'label': 'Xanh Hà Nội', 'checked': false},
  ];

  String get selectedProjectsText {
    final selected = projectList.where((e) => e['checked'] == true).map((e) => e['label']).toList();
    final allProjectNames = projectList.skip(1).map((e) => e['label']).toSet(); // bỏ "Tất cả"
    final selectedSet = selected.toSet();

    // Nếu chọn "Tất cả" hoặc chọn hết tất cả dự án con → return "Tất cả"
    if (selected.contains('Tất cả') || selectedSet.containsAll(allProjectNames)) {
      return 'Tất cả';
    }

    // Ngược lại hiển thị danh sách
    return selected.where((name) => name != 'Tất cả').join(', ');
  }

  void onItemCheckedChange(int index, bool? value) {
    setState(() {
      projectList[index]['checked'] = value ?? false;

      // Nếu chọn "Tất cả", bỏ các mục còn lại
      if (index == 0 && value == true) {
        for (int i = 1; i < projectList.length; i++) {
          projectList[i]['checked'] = false;
        }
      }
      // Nếu chọn các mục khác, bỏ chọn "Tất cả"
      else if (index != 0 && value == true) {
        projectList[0]['checked'] = false;
      }

      // Nếu không có mục nào được chọn, tự động chọn "Tất cả"
      final anyChecked = projectList.skip(1).any((e) => e['checked'] == true);
      if (!anyChecked) {
        projectList[0]['checked'] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar('Báo cáo công việc'),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bộ lọc', style: TextStyles.title),
              const Divider(color: Color(0xffE7E7E8)),
              const SizedBox(height: 10),
              Text('Dự án', style: TextStyles.title),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  return PopupMenuButton<int>(
                    offset: const Offset(0, 45),
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    itemBuilder: (context) => projectList.asMap().entries.map((entry) {
                      int index = entry.key;
                      var item = entry.value;
                      return PopupMenuItem<int>(
                        value: index,
                        padding: EdgeInsets.zero,
                        child: StatefulBuilder(
                          builder: (context, setInnerState) {
                            return CheckboxListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                              value: item['checked'],
                              onChanged: (val) {
                                setInnerState(() {
                                  onItemCheckedChange(index, val);
                                });
                              },
                              controlAffinity: ListTileControlAffinity.trailing,
                              title: Text(item['label']),
                            );
                          },
                        ),
                      );
                    }).toList(),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              selectedProjectsText,
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 10),
              TimeFilterWidget()
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: ButtonWidget(
                  title: 'Đặt lại',
                  isActive: false,
                  onPress: () {},
                ),
              ),
              SizedBox(
                width: 10,
              ),
              Expanded(
                child: ButtonWidget(
                  title: 'Áp dụng',
                  isActive: true,
                  onPress: () {
                    Navigator.pop(context, true);
                  },
                ),
              ),
            ],
          ),
        ));
  }
}
