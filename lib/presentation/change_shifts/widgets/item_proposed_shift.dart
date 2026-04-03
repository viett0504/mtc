import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/proposed_shift/proposed_shift_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ItemProposedShift extends StatelessWidget {
  final ProposedShift shift;
  final Function()? onTap;

  const ItemProposedShift({
    super.key,
    this.onTap,
    required this.shift,
  });

  Map<String, dynamic> _getStatusProps(ShiftState? state) {
    switch (state?.key) {
      case 'draft':
        return {
          'text': 'Dự thảo',
          'background': const Color(0xFFE0E0E0),
          'textColor': Colors.black87
        };
      case 'confirm':
        return {
          'text': 'Chờ duyệt',
          'background': const Color(0xFFFFE599),
          'textColor': const Color(0xFFDEA500)
        };
      case 'validate':
        return {
          'text': 'Được phê duyệt',
          'background': const Color(0xFFB0E799),
          'textColor': const Color(0xFF38761D)
        };
      case 'done':
        return {
          'text': 'Hoàn thành',
          'background': const Color(0xFFB0E799),
          'textColor': const Color(0xFF38761D)
        };
      case 'refuse':
        return {
          'text': 'Bị từ chối',
          'background': const Color(0xFFFEECEB),
          'textColor': const Color(0xFFF04438)
        };
      case 'cancel':
        return {
          'text': 'Đã hủy',
          'background': const Color(0xFFE0E0E0),
          'textColor': Colors.black54
        };
      default:
        return {
          'text': state?.value ?? 'N/A',
          'background': Colors.grey[200]!,
          'textColor': Colors.black
        };
    }
  }

  Widget _buildStatus() {
    final statusProps = _getStatusProps(shift.state);
    return Container(
      decoration: BoxDecoration(
        color: statusProps['background'],
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Text(
        statusProps['text'],
        style: TextStyles.caption.copyWith(
          color: statusProps['textColor'],
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.wysiwyg_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          shift.reason ?? '--',
                          style: TextStyles.title.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildStatus(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Người yêu cầu: ${shift.userRequest?.name ?? '--'}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Color(0xff737373)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ngày yêu cầu: ${_formatDate(shift.dateRequest)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Color(0xff737373)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Ca 1: ${shift.template?.name ?? '--'}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Color(0xff737373)),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: Icon(Icons.swap_horiz_rounded,
                            color: AppColors.primary, size: 20),
                      ),
                      Expanded(
                        child: Text(
                          'Ca 2: ${shift.templateChange?.name ?? '--'}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Color(0xff737373)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
