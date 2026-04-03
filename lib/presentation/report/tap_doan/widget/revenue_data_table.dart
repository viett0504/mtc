import 'package:base_getx/presentation/report/tap_doan/group_overview_report.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RevenueDataTable extends StatelessWidget {
  final List<RevenueDataRowModel> data;

  const RevenueDataTable({super.key, required this.data});

  String _formatNumber(int number) {
    return NumberFormat.decimalPattern('vi_VN').format(number);
  }

  @override
  Widget build(BuildContext context) {
    final totalActual = data.fold(0, (sum, item) => sum + item.actualRevenue);
    final totalTarget = data.fold(0, (sum, item) => sum + item.targetRevenue);
    final totalCompletion =
        totalTarget > 0 ? (totalActual * 100 / totalTarget).round() : 0;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeaderRow(),
              const Divider(height: 1, thickness: 1),
              ...data.map((rowData) => _buildDataRow(rowData)).toList(),
              const Divider(height: 1, thickness: 1),
              _buildFooterRow(totalActual, totalTarget, totalCompletion),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          _buildHeaderCell('Khối', width: 150),
          _buildHeaderCell('Cơ sở', width: 150),
          _buildHeaderCell('Tổng DT thực hiện',
              width: 200, alignment: CrossAxisAlignment.end),
          _buildHeaderCell('Tổng DT target',
              width: 200, alignment: CrossAxisAlignment.end),
          _buildHeaderCell('Tỷ lệ hoàn thành DT',
              width: 180, alignment: CrossAxisAlignment.end),
        ],
      ),
    );
  }

  Widget _buildDataRow(RevenueDataRowModel rowData) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: Colors.white,
      child: Row(
        children: [
          _buildCell(rowData.block, width: 150),
          _buildCell(rowData.facility, width: 150),
          _buildCell(_formatNumber(rowData.actualRevenue),
              width: 200, align: TextAlign.right),
          _buildCell(_formatNumber(rowData.targetRevenue),
              width: 200, align: TextAlign.right),
          SizedBox(
            width: 180,
            child: Align(
              alignment: Alignment.centerRight,
              child: _CompletionRateIndicator(rate: rowData.completionRate),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterRow(
      int totalActual, int totalTarget, int totalCompletion) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          _buildCell('Tổng', width: 300, isBold: true),
          _buildCell(_formatNumber(totalActual),
              width: 200, align: TextAlign.right, isBold: true),
          _buildCell(_formatNumber(totalTarget),
              width: 200, align: TextAlign.right, isBold: true),
          SizedBox(
            width: 180,
            child: Align(
              alignment: Alignment.centerRight,
              child:
                  _CompletionRateIndicator(rate: totalCompletion, isBold: true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text,
      {required double width,
      CrossAxisAlignment alignment = CrossAxisAlignment.start}) {
    return SizedBox(
      width: width,
      child: Row(
        crossAxisAlignment: alignment,
        mainAxisAlignment: alignment == CrossAxisAlignment.end
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          Text(text,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, color: Colors.black54)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_downward, size: 16, color: Colors.black54),
        ],
      ),
    );
  }

  Widget _buildCell(String text,
      {required double width,
      TextAlign align = TextAlign.left,
      bool isBold = false}) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: Colors.black87,
        ),
      ),
    );
  }
}

class _CompletionRateIndicator extends StatelessWidget {
  final int rate;
  final bool isBold;

  const _CompletionRateIndicator({required this.rate, this.isBold = false});

  Color _getBackgroundColor() {
    if (rate >= 80) return Colors.green.shade100;
    if (rate >= 50) return Colors.yellow.shade100;
    return Colors.grey.shade200;
  }

  Color _getDotColor() {
    if (rate >= 80) return Colors.green.shade700;
    if (rate >= 50) return Colors.orange.shade700;
    return Colors.grey.shade600;
  }

  Color _getTextColor() {
    if (rate >= 80) return Colors.green.shade800;
    if (rate >= 50) return Colors.orange.shade800;
    return Colors.black87;
  }

  Widget _buildChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: _getDotColor(), size: 9),
          const SizedBox(width: 6),
          Text(
            '$rate%',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: _getTextColor(),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (rate == 100) {
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _buildChip(),
          Positioned(
            right: -5,
            child: SizedBox(
              width: 22,
              height: 22,
              child: Transform.rotate(
                angle: -3.14 / 2,
                // child: CircularProgressIndicator(
                //   value: 0.25,
                //   strokeWidth: 2.5,
                //   color: Colors.orange.shade700,
                // ),
              ),
            ),
          ),
        ],
      );
    }
    return _buildChip();
  }
}
