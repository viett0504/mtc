import 'package:flutter/material.dart';

class Indicator extends StatelessWidget {
  final Color color;
  final String text;
  final bool isSquare;
  final String textValue;

  const Indicator({
    super.key,
    required this.color,
    required this.text,
    this.isSquare = true,
    required this.textValue,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 9,
          margin: const EdgeInsets.only(top: 6),
          decoration: BoxDecoration(
            color: color,
            shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: isSquare ? BorderRadius.circular(4) : null,
          ),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              textValue,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class IndicatorAssets extends StatelessWidget {
  final bool isSquare;
  final String textValue;
  final Color colorHex;
  final double inQuantity;
  final double percentEquipment;

  const IndicatorAssets({
    super.key,
    this.isSquare = true,
    required this.textValue,
    required this.colorHex,
    required this.inQuantity,
    required this.percentEquipment,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 9,
          margin: const EdgeInsets.only(top: 6),
          decoration: BoxDecoration(
            color: colorHex,
            shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: isSquare ? BorderRadius.circular(4) : null,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                textValue,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xD0000000),
                  fontWeight: FontWeight.w400,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${inQuantity.toInt()} - ${percentEquipment.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A44B0),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
