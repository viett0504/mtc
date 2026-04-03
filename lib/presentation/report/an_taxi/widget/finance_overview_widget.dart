import 'package:flutter/material.dart';
import 'package:super_tooltip/super_tooltip.dart';

class FinanceOverviewWidget extends StatelessWidget {
  final String totalProfitBeforeTax;
  final String totalExpenses;
  final String totalRevenue;

  const FinanceOverviewWidget({
    super.key,
    required this.totalProfitBeforeTax,
    required this.totalExpenses,
    required this.totalRevenue,
  });

  Widget _buildCard(
    BuildContext context,
    String title,
    String value,
    Color borderColor, {
    bool showHelpIcon = true,
    String? tooltip,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          top: BorderSide(color: borderColor, width: 3),
        ),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              if (showHelpIcon && tooltip != null) ...[
                const SizedBox(width: 4),
                SuperTooltip(
                  content: Material(
                    color: Colors.black,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        tooltip,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  backgroundColor: Colors.black,
                  borderRadius: 8,
                  arrowLength: 10,
                  arrowBaseWidth: 10,
                  popupDirection: TooltipDirection.up,
                  child: const Icon(
                    Icons.help_outline,
                    size: 16,
                    color: Colors.black,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildCard(
          context,
          "Tổng lợi nhuận trước thuế",
          totalProfitBeforeTax,
          Colors.blue,
          showHelpIcon: false,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildCard(
                context,
                "Tổng chi phí",
                totalExpenses,
                Colors.green,
                tooltip:
                    "Tổng chi phí = Giá vốn + CP biến đổi + CP cố định\n+ CP HĐ tài chính + CP khác",
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCard(
                context,
                "Tổng doanh thu",
                totalRevenue,
                Colors.grey,
                tooltip:
                    "Tổng doanh thu = DT thuần + DT HĐ tài chính\n+ Thu nhập khác",
              ),
            ),
          ],
        ),
      ],
    );
  }
}
