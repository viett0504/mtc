import 'package:base_getx/presentation/report/an_taxi/widget/sub_report_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/core/models/report/management_report_model.dart';

class InfoReportWidget extends StatefulWidget {
  final String title;
  final String value;
  final double percentageChange;
  final List<Detail>? children;

  const InfoReportWidget({
    super.key,
    required this.title,
    required this.value,
    required this.percentageChange,
    this.children,
  });

  @override
  _InfoReportWidgetState createState() => _InfoReportWidgetState();
}

class _InfoReportWidgetState extends State<InfoReportWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool hasChildren =
        widget.children != null && widget.children!.isNotEmpty;
    final Color percentageColor =
        widget.percentageChange >= 0 ? Colors.green : Colors.red;
    final IconData percentageIcon =
        widget.percentageChange >= 0 ? Icons.trending_up : Icons.trending_down;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: const EdgeInsets.symmetric(vertical: 6.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFF8d2929), width: 1.5),
          ),
          elevation: 2,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: hasChildren
                ? () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  }
                : null,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.center,
                      //   children: [
                      //     Icon(
                      //       percentageIcon,
                      //       color: percentageColor,
                      //       size: 16,
                      //     ),
                      //     const SizedBox(width: 4),
                      //     Text(
                      //       '${(widget.percentageChange.abs() * 100).toStringAsFixed(0)}%',
                      //       style: TextStyle(
                      //         color: percentageColor,
                      //         fontSize: 14,
                      //         fontWeight: FontWeight.w500,
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      if (hasChildren)
                        Icon(
                          _isExpanded ? Icons.expand_less : Icons.expand_more,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
        if (hasChildren && _isExpanded)
          Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Card(
              color: Colors.transparent,
              elevation: 0,
              child: Column(
                children: [
                  Column(
                    children: widget.children!
                        .map((child) => SubReportItemWidget(detail: child))
                        .toList(),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 2.0),
                      elevation: 2,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            _isExpanded = false;
                          });
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Thu gọn',
                                style: TextStyle(color: Color(0xFF8d2929)),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.expand_less,
                                  size: 20, color: Color(0xFF8d2929)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
      ],
    );
  }
}
