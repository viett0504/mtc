import 'package:base_getx/presentation/work_report/widget/ItemTop.dart';
import 'package:flutter/material.dart';

class TopStaff extends StatefulWidget {
  const TopStaff({super.key});

  @override
  State<TopStaff> createState() => _TopStaffState();
}

class _TopStaffState extends State<TopStaff> {
  bool showAll = false;

  final List<Map<String, dynamic>> staffData = [
    {'name': 'Phạm Minh Tú', 'expired': 3, 'total': 30},
    {'name': 'Đỗ Văn Sáng', 'expired': 1, 'total': 28},
    {'name': 'Trương Minh Công', 'expired': 5, 'total': 25},
    {'name': 'Trương Minh Công', 'expired': 0, 'total': 22},
    {'name': 'Trương Minh Công', 'expired': 2, 'total': 20},
    {'name': 'Trương Minh Công', 'expired': 1, 'total': 19},
    {'name': 'Trương Minh Công', 'expired': 3, 'total': 17},
    {'name': 'Trương Minh Công', 'expired': 1, 'total': 15},
    {'name': 'Trương Minh Công', 'expired': 2, 'total': 12},
    {'name': 'Trương Minh Công', 'expired': 4, 'total': 10},
  ];

  @override
  Widget build(BuildContext context) {
    final displayedData = showAll ? staffData : staffData.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top 10 nhân viên có số việc nhiều nhất',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          ...displayedData.asMap().entries.map((entry) {
            final index = entry.key;
            final data = entry.value;
            return ItemTop(
              name: data['name'],
              expired: data['expired'],
              total: data['total'],
              index: index,
            );
          }).toList(),
          if (staffData.length > 3)
            Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    showAll = !showAll;
                  });
                },
                child: Text(
                  showAll ? 'Thu gọn' : 'Xem thêm',
                  style: const TextStyle(color: Color(0xFF8D2929)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
