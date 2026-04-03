import 'package:flutter/material.dart';

class UptimeHistoryTable extends StatelessWidget {
  final List<Map<String, dynamic>> uptimeHistory;
  final String? unit;

  const UptimeHistoryTable({
    super.key,
    required this.uptimeHistory,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    if (uptimeHistory.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: const Center(
          child: Text(
            'Không có dữ liệu lịch sử hoạt động.',
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: uptimeHistory.length,
      itemBuilder: (context, index) {
        final entry = uptimeHistory[index];

        final date = entry['date'] ?? '';
        final uptime = entry['uptime'] ?? '';
        final headValue = entry['head_value'] ?? '0';
        final lastValue = entry['last_value'] ?? '';

        String formatVietnamTime(String? utcString) {
          if (utcString == null) return '--';
          try {
            DateTime utcTime = DateTime.parse(utcString).toUtc();
            DateTime vietnamTime = utcTime.add(const Duration(hours: 7));
            return '${vietnamTime.day.toString().padLeft(2, '0')}/'
                '${vietnamTime.month.toString().padLeft(2, '0')}/'
                '${vietnamTime.year} '
                '${vietnamTime.hour.toString().padLeft(2, '0')}:'
                '${vietnamTime.minute.toString().padLeft(2, '0')}:'
                '${vietnamTime.second.toString().padLeft(2, '0')}';
          } catch (e) {
            return '--';
          }
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
          // Điều chỉnh padding cho đẹp hơn
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ngày ghi: ${formatVietnamTime(date)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        uptime,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2196F3),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Số ghi đầu: $headValue',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      'Số ghi cuối: $lastValue',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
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
  }
}
