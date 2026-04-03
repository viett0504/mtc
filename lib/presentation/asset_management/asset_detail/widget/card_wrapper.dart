import 'package:flutter/material.dart';

class CardWrapper extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final String? badge;
  final Color? badgeColor;

  const CardWrapper(
      {required this.title,
      required this.children,
      this.badge,
      this.badgeColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              const Spacer(),
              if (badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor ?? Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(badge!,
                      style:
                          const TextStyle(fontSize: 12, color: Colors.white)),
                )
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
