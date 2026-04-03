import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/payslip/controller.dart';
import 'package:base_getx/utils/extensions/date_extentsion.dart';
import 'package:base_getx/utils/extensions/num_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DailyWageView extends StatefulWidget {
  const DailyWageView({super.key});

  @override
  State<DailyWageView> createState() => _DailyWageViewState();
}

class _DailyWageViewState extends State<DailyWageView> {
  final _controller = PayslipController.call;

  @override
  void initState() {
    super.initState();
  }

  /// Hàm helper: hiển thị giá trị an toàn
  String _safeValue(dynamic value, {bool isCurrency = false, bool isDate = false}) {
    if (value == null) return isCurrency ? '0' : '-';

    if (isCurrency) {
      return (value as num).toCurrencyStr();
    }

    if (isDate && value.toString().isNotEmpty) {
      try {
        return DateTime.parse(value).dayMonthYear();
      } catch (_) {
        return '-';
      }
    }

    if (value is num) {
      return value == 0 ? '0' : value.toStringAsFixed(value % 1 == 0 ? 0 : 1);
    }

    if (value.toString().isEmpty) {
      return '-';
    }

    return value.toString();
  }

  Widget _buildCard({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: child,
      );

  Widget _buildInfoRow(String label, String value, {Color? valueColor, bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyles.bodyText.copyWith(
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              value,
              style: (bold ? TextStyles.caption2 : TextStyles.caption).copyWith(
                color: valueColor ?? Colors.black,
                fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      );

  Widget _buildDivider() => const Divider(color: Color(0xFFE5E5E5), height: 1);

  Widget _buildSectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          title,
          style: TextStyles.bodyText.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
    //   if (_controller.isInitialLoading && _controller.currentWage.dateFrom.isEmpty) {
    //     return const Center(child: CircularProgressIndicator());
    //   }

      final wage = _controller.currentWage;

      return RefreshIndicator(
        onRefresh: _controller.refreshWage,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Thông tin Cache và Refresh ---
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 14, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _controller.getCacheInfo(),
                        style: TextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: _controller.refreshWage,
                      child: const Icon(Icons.refresh, size: 20, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- Chu kỳ lương hiện tại ---
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Chu kỳ lương hiện tại'),
                    _buildInfoRow('Từ ngày', _safeValue(wage.dateFrom, isDate: true)),
                    _buildDivider(),
                    _buildInfoRow('Đến ngày', _safeValue(wage.dateTo, isDate: true)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- Chi tiết thu nhập ---
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Chi tiết thu nhập trên HĐLĐ'),
                    _buildInfoRow('Lương cơ bản', _safeValue(wage.wage, isCurrency: true)),
                    _buildDivider(),
                    _buildInfoRow('Thưởng YTCLCV', _safeValue(wage.ytcl, isCurrency: true)),
                    _buildDivider(),
                    _buildInfoRow('Công chuẩn', _safeValue(wage.dutyWorkingDays)),
                    _buildDivider(),
                    _buildInfoRow('Chi tiết ngày công tính đến ngày', _safeValue(wage.date, isDate: true)),
                    _buildDivider(),
                    _buildInfoRow(
                      'Tổng tiền công tạm tính:',
                      _safeValue(wage.currentWage, isCurrency: true),
                      valueColor: AppColors.redError,
                      bold: true,
                    ),
                    _buildDivider(),
                    _buildInfoRow('Lương cơ bản tạm tính', _safeValue(wage.currentBasicWage, isCurrency: true)),
                    _buildDivider(),
                    _buildInfoRow('Thưởng YTCLCV tạm tính', _safeValue(wage.currentYtclWage, isCurrency: true)),
                    _buildDivider(),
                    _buildInfoRow(
                      'Lương ca đêm tạm tính',
                      _safeValue(wage.currentNightWage, isCurrency: true),
                    ),
                    _buildDivider(),
                    _buildInfoRow('Tăng ca tạm tính', _safeValue(wage.currentOtWage, isCurrency: true)),
                    _buildDivider(),
                    _buildInfoRow('Tổng phụ cấp tạm tính', _safeValue(wage.currentAllowance, isCurrency: true)),
                    _buildDivider(),
                    _buildInfoRow('Khoảng thưởng tạm tính', _safeValue(wage.totalBonus, isCurrency: true)),
                    _buildDivider(),
                    _buildInfoRow('Khoản phạt tạm tính', _safeValue(wage.totalDeduction, isCurrency: true)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- Ngày công đi làm ---
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Ngày công đi làm'),
                    _buildInfoRow(
                      'Số ngày đã làm việc',
                      '${_safeValue(wage.workedDays)}/${_safeValue(wage.dutyWorkingDays)}',
                      valueColor: AppColors.primary,
                    ),
                    _buildDivider(),
                    _buildInfoRow('Số giờ đã làm việc', _safeValue(wage.workedHours)),
                    _buildDivider(),
                    // _buildInfoRow('Ngày phải làm còn lại', _safeValue(wage.calendarWorkingDays)),
                    // _buildDivider(),
                    // _buildInfoRow('Giờ phải làm còn lại', _safeValue(wage.dutyWorkingHours)),
                    // _buildDivider(),
                    _buildInfoRow('Ngày phép', _safeValue(wage.totalLeaveDays)),
                    _buildDivider(),
                    _buildInfoRow('Ngày bù', _safeValue(wage.totalCompensatoryDays)),
                    _buildDivider(),
                    _buildInfoRow('Tăng ca', _safeValue(wage.totalOtDays)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      );
    });
  }
}
