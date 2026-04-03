import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class InvoiceDetail extends StatelessWidget {
  final String content;
  final String data;

  const InvoiceDetail({
    super.key,
    required this.content,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(content, style: TextStyles.bodyText),
          ),
          Expanded(
            flex: 6,
            child: Text(
              data,
              textAlign: TextAlign.right,
              style: TextStyles.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}
