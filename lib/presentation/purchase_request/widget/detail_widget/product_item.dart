
import 'package:flutter/material.dart';

class ProductItem extends StatelessWidget {
  final String? name;
  final String quantity;
  final String? description;

  const ProductItem({super.key, this.name, required this.quantity, this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(name ?? '---',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(quantity, style: const TextStyle(fontWeight: FontWeight.w500)),
                ),
              ),
            ],
          ),
          // const SizedBox(height: 6),
          // Text(description ?? ''),
        ],
      ),
    );
  }
}
