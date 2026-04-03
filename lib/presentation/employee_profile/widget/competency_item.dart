import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/widget_extensions.dart';

/// Model UI (bạn map từ API model sang)
class CompetencyItem {
  final dynamic id;
  final String? title;

  final String? content;        // Nội dung đánh giá
  final String? achieved;       // Thực đạt
  final String? evidence;       // Căn cứ
  final num? score;             // Điểm
  final String? managerComment; // Nhận xét quản lý

  CompetencyItem({
    this.id,
    this.title,
    this.content,
    this.achieved,
    this.evidence,
    this.score,
    this.managerComment,
  });
}

class CompetencyDetailCard extends StatefulWidget {
  final String? title;
  final List<CompetencyItem> items;

  const CompetencyDetailCard({
    super.key,
    this.title,
    required this.items,
  });

  @override
  State<CompetencyDetailCard> createState() => _CompetencyDetailCardState();
}

class _CompetencyDetailCardState extends State<CompetencyDetailCard> {
  final Set<String> _open = <String>{};

  bool _isOpen(String k) => _open.contains(k);
  void _toggle(String k) => setState(() => _isOpen(k) ? _open.remove(k) : _open.add(k));

  String _txt(String? v) => (v == null || v.trim().isEmpty) ? '--' : v.trim();
  String _num(num? v) => v == null ? '--' : v.toString();

  Widget _leftIcon({required bool expanded, required VoidCallback onTap}) {
    if (expanded) {
      return InkWell(
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.only(right: 8, top: 2),
          child: Icon(Icons.arrow_drop_down, size: 22, color: Colors.black),
        ),
      );
    }
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        margin: const EdgeInsets.only(right: 8, top: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF88A8C8),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF6E8EAE), width: 1),
        ),
        child: const Icon(Icons.play_arrow_rounded, size: 14, color: Colors.white),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(v, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _expandItem({
    required String keyId,
    required String title,
    required CompetencyItem item,
  }) {
    final expanded = _isOpen(keyId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _leftIcon(expanded: expanded, onTap: () => _toggle(keyId)),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),

        if (expanded) ...[
          const SizedBox(height: 12),
          _kv('Nội dung đánh giá', _txt(item.content)),
          _kv('Thực đạt', _txt(item.achieved)),
          _kv('Căn cứ', _txt(item.evidence)),
          _kv('Điểm', _num(item.score)),
          _kv('Nhận xét quản lý', _txt(item.managerComment)),
          const SizedBox(height: 2),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.only(top: 14, bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
              child: Text(
                widget.title!,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
          ],

          _sectionTitle('Chi tiết Đánh giá năng lực').paddingSymmetric(horizontal: 16),

          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text('--', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            )
          else
            ...List.generate(items.length, (i) {
              final it = items[i];
              final keyId = 'C_${it.id ?? i}';

              return Column(
                children: [
                  _expandItem(
                    keyId: keyId,
                    title: _txt(it.title),
                    item: it,
                  ).paddingSymmetric(horizontal: 16),
                  const Divider(color: Color(0xffE7E7E8), height: 0)
                      .paddingSymmetric(vertical: 10, horizontal: 16),
                ],
              );
            }),
        ],
      ),
    );
  }
}
