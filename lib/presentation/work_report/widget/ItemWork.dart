import 'package:flutter/material.dart';

class ItemWork extends StatelessWidget {
  final String name;
  final String deadline;
  final String projectName;
  final String? status;

  const ItemWork({
    super.key,
    required this.name,
    required this.deadline,
    required this.projectName,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(0),
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      child: Row(
        children: [
          const Icon(Icons.library_add_check_sharp, color: Color(0xFF8D2929)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                      fontSize: 14, color: Colors.black), // Simplified style
                ),
                Text(
                  'Hạn chót: $deadline',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                      color: Colors.black87),
                ),
                Text(
                  'Dự án: $projectName',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                      color: Colors.black87),
                ),
              ],
            ),
          ),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: status!.contains('Còn')
                    ? Color(0xFFF89A04)
                    : status!.contains('Trễ')
                        ? Color(0xFFF04438)
                        : Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$status',
                style: TextStyle(color: Colors.white),
              ))
        ],
      ),
    );
  }
}
