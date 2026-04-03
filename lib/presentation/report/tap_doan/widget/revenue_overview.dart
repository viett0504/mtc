import 'package:flutter/material.dart';

class RevenueOverviewSection extends StatelessWidget {
  const RevenueOverviewSection({super.key});

  Widget _buildCard(String title, String value, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border(top: BorderSide(color: borderColor, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Colors.black, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const String revenueValue = "2.482.289.708";
    return Column(
      children: [
        _buildCard(
            'Tổng DT VF Showroom', revenueValue, const Color(0xFF4285F4)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildCard(
                  'Tổng DT XDV', revenueValue, const Color(0xFF34A853)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildCard(
                  'Tổng DT Trạm sạc', revenueValue, const Color(0xFF5F6368)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildCard(
                'Tổng DT Xanh SM',
                revenueValue,
                const Color(0xFFEA4335),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildCard(
                'Tổng DT An Taxi',
                revenueValue,
                const Color(0xFFFBBC05),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
