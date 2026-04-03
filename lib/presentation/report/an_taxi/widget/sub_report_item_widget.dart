import 'package:base_getx/common/utils/formatter.dart';
import 'package:base_getx/core/models/report/management_report_model.dart';
import 'package:flutter/material.dart';

class SubReportItemWidget extends StatefulWidget {
  final Detail detail;

  const SubReportItemWidget({super.key, required this.detail});

  @override
  State<SubReportItemWidget> createState() => _SubReportItemWidgetState();
}

class _SubReportItemWidgetState extends State<SubReportItemWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool hasChildren =
        widget.detail.children != null && widget.detail.children!.isNotEmpty;

    return Card(
      // shape: RoundedRectangleBorder(
      //   borderRadius: BorderRadius.circular(12),
      //   side: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
      // ),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: hasChildren
                  ? () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    }
                  : null,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.detail.name ?? '--',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        formatCurrency(widget.detail.nowValue),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  if (hasChildren) const SizedBox(height: 6),
                  if (hasChildren)
                    Center(
                      child: Icon(
                        _isExpanded ? Icons.expand_less : Icons.expand_more,
                        size: 20,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),
            if (hasChildren && _isExpanded)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Column(
                  children: widget.detail.children!
                      .map((grandChild) => _buildGrandChildItem(grandChild))
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrandChildItem(Detail grandChild) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  grandChild.name ?? '--',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                  ),
                ),
              ),
              Text(
                formatCurrency(grandChild.nowValue),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: Colors.grey.shade200,
        ),
      ],
    );
  }
}
