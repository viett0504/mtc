import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class MaintenanceRequestChips {
  const MaintenanceRequestChips._();

  // ============== PUBLIC WIDGETS ==============
  static String typeLabel(String? maintenanceType) =>
      _maintenanceTypeLabel(maintenanceType);

  static Widget typeChip(String? maintenanceType) {
    final label = _maintenanceTypeLabel(maintenanceType);
    final style = _maintenanceTypeStyle(maintenanceType);
    return _chip(label, style.fg, style.bg, style.border);
  }

  /// Trả về null nếu state rỗng/false => không render
  static Widget? statusChip(String? state) {
    final label = _statusLabel(state);
    if (label == null) return null;
    final style = _statusStyle(state);
    return _chip(label, style.fg, style.bg, style.border);
  }

  // ============== CHIP CORE ==============

  static Widget _chip(String text, Color fg, Color bg, Color border) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Text(
        text,
        style: TextStyles.text12.copyWith(color: fg),
      ),
    );
  }

  // ============== TYPE MAPPING ==============

  static String _maintenanceTypeLabel(String? raw) {
    final v = (raw ?? '').trim().toLowerCase();
    if (v.isEmpty) return 'Không xác định';

    switch (v) {
      case 'preventive':
        return 'Phòng ngừa';
      case 'corrective':
        return 'Sửa chữa';
      default:
        return raw!.trim();
    }
  }

  static _ChipStyle _maintenanceTypeStyle(String? raw) {
    final v = (raw ?? '').trim().toLowerCase();

    if (v == 'preventive') {
      return const _ChipStyle(
        fg: Color(0xFF2E7D32),
        bg: Color(0xFFFFFFFF),
        border: Color(0xFF2E7D32),
      );
    }

    if (v == 'corrective') {
      return const _ChipStyle(
        fg: Color(0xFF1565C0),
        bg: Color(0xFFFFFFFF),
        border: Color(0xFF1565C0),
      );
    }

    return const _ChipStyle(
      fg: Color(0xFF6B7280),
      bg: Color(0xFFFFFFFF),
      border: Color(0xFFE5E7EB),
    );
  }

  // ============== STATUS MAPPING ==============

  static String? _statusLabel(String? raw) {
    final v = (raw ?? '').trim().toLowerCase();
    if (v.isEmpty || v == 'false') return null;

    switch (v) {
      case 'draft':
        return 'Đã phân công';
      case 'in_progress':
      case 'doing':
        return 'Đang thực hiện';
      case 'done':
        return 'Hoàn thành';
      default:
        return raw!.trim();
    }
  }

  static _ChipStyle _statusStyle(String? raw) {
    final v = (raw ?? '').trim().toLowerCase();

    switch (v) {
      case 'draft':
        return const _ChipStyle(
          fg: Color(0xFFababab),
          bg: Color(0xFFf1f1f1),
          border: Color(0xFFFFFFFF),
        );
      case 'in_progress':
      case 'doing':
        return const _ChipStyle(
          fg: Color(0xFFB26A00),
          bg: Color(0xFFFFF1D6),
          border: Color(0xFFFFFFFF),
        );
      case 'done':
        return const _ChipStyle(
          fg: Color(0xFF2E7D32),
          bg: Color(0xFFE9F6EA),
          border: Color(0xFFFFFFFF),
        );
      default:
        return const _ChipStyle(
          fg: Color(0xFF6B7280),
          bg: Color(0xFFF3F4F6),
          border: Color(0xFFE5E7EB),
        );
    }
  }
}

class _ChipStyle {
  final Color fg;
  final Color bg;
  final Color border;

  const _ChipStyle({
    required this.fg,
    required this.bg,
    required this.border,
  });
}
