import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:flutter/material.dart';
import 'package:timeline_tile/timeline_tile.dart';

class TimelineWidget extends StatelessWidget {
  final List<MessageId> messages;

  const TimelineWidget({super.key, required this.messages});

  Color _getTimelineColor(String body) {
    final text = body.toLowerCase();

    if (text.contains('từ chối') || text.contains('bị từ chối')) return Colors.red;
    if (text.contains('đã phê duyệt') || text.contains('đã duyệt')) return Colors.green;
    if (text.contains('chờ duyệt') || text.contains('đang phê duyệt')) return Colors.orange;
    if (text.contains('được tạo') || text.contains('tạo')) return Colors.blueGrey;
    if (text.contains('đã thanh toán')) return Colors.blue;
    if (text.contains('hoàn thành')) return Colors.green.shade700;
    return Colors.grey;
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...messages.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final color = _getTimelineColor(item.body ?? '');
          return TimelineTile(
            alignment: TimelineAlign.start,
            lineXY: 0.1,
            isFirst: index == 0,
            isLast: index == messages.length - 1,
            beforeLineStyle: LineStyle(color: color, thickness: 1),
            afterLineStyle: LineStyle(color: color, thickness: 1),
            indicatorStyle: IndicatorStyle(color: color, width: 10, height: 10),
            endChild: Container(
              margin: const EdgeInsets.only(bottom: 16, left: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(getTimelineTitle(item.body.toString().toLowerCase()), style: TextStyles.text14.copyWith(fontWeight: FontWeight.bold,color: _getTimelineColor(item.body.toString()))),
                  const SizedBox(height: 4),
                  Text('Người thực hiện: ${item.authorId?.name ?? "---"}',style: TextStyles.text14.copyWith(color: _getTimelineColor(item.body.toString())),),
                  const SizedBox(height: 2),
                  Text(item.date.toString(), style: TextStyles.title2),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
  String getTimelineTitle(String? html) {
    final text = html?.toLowerCase() ?? '';
    if (text.isEmpty) return 'Cập nhật';

    if (text.contains('bị từ chối') || text.contains('từ chối')) return 'Đơn bị từ chối';
    if (text.contains('đã phê duyệt')) return 'Đơn đã phê duyệt';
    if (text.contains('đã duyệt')) return 'Đơn đã được duyệt';
    if (text.contains('chờ duyệt')) return 'Đơn chờ duyệt';
    if (text.contains('đang phê duyệt') || text.contains('đề nghị phê duyệt')) return 'Đang phê duyệt';
    if (text.contains('đã thanh toán')) return 'Đã thanh toán';
    if (text.contains('hoàn thành')) return 'Đã hoàn thành';
    if (text.contains('được tạo') || text.contains('tạo')) return 'Đơn đã tạo';

    return 'Cập nhật';
  }

}