import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:get/get_utils/src/extensions/widget_extensions.dart';

class RewardDisciplineTable extends StatefulWidget {
  final String? title;
  final ReportData? report;

  const RewardDisciplineTable({
    super.key,
    this.title,
    required this.report,
  });

  @override
  State<RewardDisciplineTable> createState() => _RewardDisciplineTableState();
}

class _RewardDisciplineTableState extends State<RewardDisciplineTable> {
  final Set<String> _open = <String>{};

  final _moneyFmt = NumberFormat('#,##0', 'vi_VN');
  final _dateFmt = DateFormat('dd/MM/yyyy');

  bool _isOpen(String k) => _open.contains(k);
  void _toggle(String k) => setState(() => _isOpen(k) ? _open.remove(k) : _open.add(k));

  String _money(num? v) => v == null ? '--' : _moneyFmt.format(v);
  String _txt(String? v) => (v == null || v.trim().isEmpty) ? '--' : v.trim();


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


  String _disciplineTitle(Discipline d, int i) {
    final group = _txt(d.group?.name);
    final left = _txt(d.line?.name);
    return group == '--' ? left : '$left - $group';
  }


  String _rewardTitle(Reward r, int i) {
    final group = _txt(r.group?.name);
    final left = '${r.description}';
    return group == '--' ? left : '$left - $group';
  }

  String _viRewardMethod(String? raw) {
    final original = (raw ?? '').trim();
    if (original.isEmpty) return '--';

    const map = <String, String>{
      'certificate': 'Giấy khen',
      'cash': 'Tiền mặt',
      'honor': 'Vinh danh',
      'bank_transfer': 'Chuyển khoản',
    };

    return map[original.toLowerCase()] ?? original; // ✅ không có thì giữ nguyên
  }


  Widget _expandItem({
    required String keyId,
    required String title,
    required Widget detail,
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
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          ],
        ),
        if (expanded) ...[
          const SizedBox(height: 10),
          detail,
        ],
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final disciplines = widget.report?.disciplines ?? const <Discipline>[];
    final rewards = widget.report?.rewards ?? const <Reward>[];

    return Container(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          widget.title != null
              ? Container(
            width: MediaQuery.sizeOf(context).width * 0.6,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border.symmetric(
                vertical: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Text(
              widget.title!,
              style: TextStyles.bodyText.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          )
              : const SizedBox.shrink(),

          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(widget.title == null ? 16 : 0),
                topRight: const Radius.circular(16),
                bottomLeft: const Radius.circular(16),
                bottomRight: const Radius.circular(16),
              ),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionLabel('Các vi phạm'),

                if (disciplines.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      '--',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  )
                else
                  ...List.generate(disciplines.length, (i) {
                    final d = disciplines[i];
                    final keyId = 'D_${d.id ?? i}';
                    return Column(
                      children: [
                        _expandItem(
                          keyId: keyId,
                          title: _disciplineTitle(d, i),
                          detail: _disciplineDetail(d),
                        ),
                        const Divider(color: Color(0xffE7E7E8), height: 0)
                            .paddingSymmetric(vertical: 10),
                      ],
                    );
                  }),

                _sectionLabel('Các khen thưởng'),

                if (rewards.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Text(
                      '--',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  )
                else
                  ...List.generate(rewards.length, (i) {
                    final r = rewards[i];
                    final keyId = 'R_${r.id ?? i}';
                    final isLast = i == rewards.length - 1;
                    return Column(
                      children: [
                        _expandItem(
                          keyId: keyId,
                          title: _rewardTitle(r, i),
                          detail: _rewardDetail(r),
                        ),
                        if (!isLast)
                          const Divider(color: Color(0xffE7E7E8), height: 0)
                              .paddingSymmetric(vertical: 10),
                        if (isLast) const SizedBox(height: 12),
                      ],
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _rewardDetail(Reward r) {
    final method = _viRewardMethod(r.method);

    return Text('Hình thức khen thưởng: $method', style: const TextStyle(fontSize: 14));
  }
  Widget _disciplineDetail(Discipline d) {
    final action = _txt(d.method);
    return Text('Hình thức xử lý: $action', style: const TextStyle(fontSize: 14));
  }


}
