import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/product_purchase_model/product_purchase_detail_model.dart';
import 'package:base_getx/presentation/product_purchase_request/purchase_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:timeline_tile/timeline_tile.dart';

class ApprovalTimeline extends StatelessWidget {
  final List<Message> messages;
  final ProductPurchaseDetailController controller;

  const ApprovalTimeline({super.key, required this.messages, required this.controller});

  Color _getTimelineColor(String body) {
    if (body.contains('phê duyệt')) return Colors.green;
    if (body.contains('chờ duyệt')) return Colors.orange;
    if (body.contains('tạo')) return Colors.black87;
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
                  Text(controller.getTimelineTitle(item.body), style: TextStyles.text14.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Người thực hiện: ${item.author?.name ?? "---"}'),
                  const SizedBox(height: 2),
                  Text(controller.formatDate(item.date), style: TextStyles.title2),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}