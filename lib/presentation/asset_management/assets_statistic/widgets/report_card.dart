import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';


class RpItem  {
  final String title;
  final String imagePath;
  final IconData icon2;
  final String route;
  RpItem({
    required this.title,
    required this.imagePath,
    required this.icon2,
    required this.route
  });
}
class ReportCard extends StatefulWidget {
  const ReportCard({super.key, required this.item, required this.onClick});
  final RpItem item;
  final VoidCallback onClick;
  @override
  State<ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<ReportCard>  {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onClick,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color:  Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
                borderRadius: BorderRadius.circular(14)

            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      widget.item.imagePath,
                      width: 32,
                      height: 32,
                    ),

                    const SizedBox(width: 12),

                    Text(
                      widget.item.title,
                      style: TextStyles.caption2.copyWith(fontWeight: FontWeight.w500)
                    ),
                  ],
                ),
                Icon(
                  widget.item.icon2,
                  size: 16,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

