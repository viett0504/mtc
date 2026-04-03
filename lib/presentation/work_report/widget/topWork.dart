import 'package:base_getx/presentation/work_report/widget/ItemWork.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/config/style/text_styles.dart';

class TopWork extends StatefulWidget {
  final String title;
  final int total;
  final List<ItemWork> details;
  final bool workDetail;
  final bool showDropdown;
  final String? status;

  const TopWork({
    super.key,
    required this.title,
    required this.total,
    required this.details,
    required this.workDetail,
    this.status,
    this.showDropdown = true,
  });

  @override
  State<TopWork> createState() => _ItemWorkState();
}

class _ItemWorkState extends State<TopWork> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.featured_play_list, color: Color(0xFF8D2929)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: TextStyles.caption2),
                    const SizedBox(height: 4),
                    Text(
                      'Tổng số công việc: ${widget.total}',
                      style: const TextStyle(
                        fontFamily: Fonts.lexend,
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.showDropdown)
                IconButton(
                  icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
                  onPressed: () {
                    setState(() {
                      _expanded = !_expanded;
                    });
                  },
                ),
            ],
          ),
          if ((widget.showDropdown ? _expanded : true) && widget.workDetail)
            Column(
              children: widget.details.map((detail) {
                return ItemWork(
                  name: detail.name,
                  deadline: detail.deadline,
                  projectName: detail.projectName,
                  status: '',
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
