import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/business/business_v2/detail_business_model.dart';
import 'package:flutter/material.dart';
import 'package:timeline_tile/timeline_tile.dart';

class TimelineWidget extends StatelessWidget {
  final List<Message> messages;

  const TimelineWidget({super.key, required this.messages});

  Color _getTimelineColor(String body) {
    if (body.contains('phê duyệt')) return Colors.green;
    if (body.contains('Đã được phê duyệt')) return Colors.green;
    if (body.contains('chờ duyệt')) return Colors.orange;
    if (body.contains('tạo')) return Colors.black87;
    if (body.contains('từ chối')) return Colors.red;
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
                  Text('Người thực hiện: ${item.author?.name ?? "---"}',style: TextStyles.text14.copyWith(color: _getTimelineColor(item.body.toString())),),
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
    if (html == null || html.isEmpty) return 'Cập nhật';
    if (html.contains('Đã phê duyệt'.toLowerCase())) return 'Đơn đã phê duyệt';
    if (html.contains('Đã được phê duyệt'.toLowerCase())) return 'Đơn đã phê duyệt';
    if (html.contains('Đang phê duyệt'.toLowerCase())) return 'Đang phê duyệt';
    if (html.contains('Bị từ chối'.toLowerCase())) return 'Đơn đã bị từ chối';
    if (html.contains('Đã thanh toán'.toLowerCase())) return 'Đã thanh toán';
    if (html.contains('Mới'.toLowerCase())) return 'Mới';
    if (html.contains('Chờ duyệt'.toLowerCase())) return 'Đơn đang chờ duyệt';
    if (html.contains('được tạo'.toLowerCase())) return 'Đơn đã tạo';
    return 'Cập nhật';
  }
}