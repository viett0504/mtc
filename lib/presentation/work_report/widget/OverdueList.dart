import 'package:base_getx/presentation/work_report/widget/ItemWork.dart';
import 'package:flutter/material.dart';

class Overduelist extends StatefulWidget {
  const Overduelist({super.key});

  @override
  State<Overduelist> createState() => _OverduelistState();
}

class _OverduelistState extends State<Overduelist> {
  bool showAll = false;
  final List<ItemWork> workDetails = [
    const ItemWork(
      name: 'Thiết kế UIUX',
      deadline: '25/06/2025',
      projectName: 'App Mobile',
      status: 'Trễ 1 ngày',
    ),
    const ItemWork(
      name: 'Thiết kế UIUX',
      deadline: '25/06/2025',
      projectName: 'App Mobile',
      status: 'Còn 1 ngày',
    ),
    const ItemWork(
      name: 'Thiết kế UIUX',
      deadline: '30/06/2025',
      projectName: 'HRM',
      status: 'Trễ 1 ngày',
    ),
    const ItemWork(
      name: 'Thiết kế UIUX',
      deadline: '01/07/2025',
      projectName: 'HRM',
      status: 'Còn 1 ngày',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12), // Bo tròn góc
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Công việc sắp/đã quá hạn', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 6),
          ...workDetails
              .asMap()
              .entries
              .take(showAll ? workDetails.length : 3)
              .map((entry) => entry.value)
              .toList(),
          if (workDetails.length > 3)
            TextButton(
              onPressed: () {
                setState(() {
                  showAll = !showAll;
                });
              },
              child: Center(child: Text(showAll ? 'Ẩn bớt' : 'Xem thêm')),
            ),
        ],
      ),
    );
  }
}