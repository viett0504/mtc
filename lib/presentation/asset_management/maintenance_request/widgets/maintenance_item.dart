import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_model.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/widgets/chip.dart';
import 'package:flutter/material.dart';


class MaintenanceRequestItem extends StatelessWidget {
  final MaintenanceRequestDatum data;
  final String? state;

  final VoidCallback? onTap;

  const MaintenanceRequestItem({
    super.key,
    required this.data,
    this.state,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = (data.name ?? '--').trim();
    final description = (data.equipmentId?.name ?? '--').trim();

    final fromDate = _formatDate(data.requestDate);
    final toDate = _formatDate(data.requestDateEnd);

    final statusChip = MaintenanceRequestChips.statusChip(data.state);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9E9E9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Title + state chip bên phải
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.text14,
                  ),
                ),
                const SizedBox(width: 10),
                if (statusChip != null) statusChip,
              ],
            ),

            const SizedBox(height: 10),

            // ✅ Type chip (loại bảo trì)
            MaintenanceRequestChips.typeChip(data.maintenanceType),

            const SizedBox(height: 10),

            // Description
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14.5, color: Color(0xFF666666)),
            ),
            const SizedBox(height: 6),

            // Date range
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14.5, color: Color(0xFF666666)),
                children: [
                  const TextSpan(text: 'Từ '),
                  TextSpan(text: fromDate),
                  const TextSpan(text: ' đến '),
                  TextSpan(
                    text: toDate,
                    style: const TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Date helper ----------------
  static String _formatDate(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty || s == 'false') return '--';

    final parts = s.split(' ');
    final date = parts.first;
    final seg = date.split('-');
    if (seg.length == 3) {
      final y = seg[0];
      final m = seg[1].padLeft(2, '0');
      final d = seg[2].padLeft(2, '0');
      return '$d/$m/$y';
    }
    return s;
  }
}
