import 'package:flutter/material.dart';

class ItemInvoice extends StatelessWidget {
  final String title;
  final bool isExpanded;
  final VoidCallback onToggle;

  const ItemInvoice({
    super.key,
    required this.title,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 14),
              ),
            ],
          ),
          IconButton(
            icon: Icon(
              isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
            ),
            onPressed: onToggle,
          ),
        ],
      ),
    );
  }
}
