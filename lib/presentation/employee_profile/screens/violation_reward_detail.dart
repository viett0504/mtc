import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/employee_profile/_mocks/field_mocks.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:base_getx/presentation/employee_profile/widget/commom_table.dart';
import 'package:base_getx/presentation/employee_profile/widget/header.dart';
import 'package:base_getx/presentation/organization/widgets/appBarWithHomeIcon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

const double _iconSize = 24;

enum Type { reward, discipline }

class ViolationRewardArgs {
  final Type type;
  final String id;
  final int employeeId;

  ViolationRewardArgs({
    required this.type,
    required this.id,
    required this.employeeId,
  });
  factory ViolationRewardArgs.from(dynamic raw) {
    if (raw is ViolationRewardArgs) return raw;

    final m = (raw as Map?) ?? {};
    final t = (m['type'] ?? '').toString().toLowerCase();

    return ViolationRewardArgs(
      type: (t == 'discipline') ? Type.discipline : Type.reward,
      id: (m['id'] ?? '0').toString(),
      employeeId: int.tryParse('${m['employeeId'] ?? 0}') ?? 0,
    );
  }
}

class VRDetailVM {
  final String appBarTitle;
  final String dateText;
  final String tableTitle;
  final List<Map<String, String>> tableData;

  VRDetailVM({
    required this.appBarTitle,
    required this.dateText,
    required this.tableTitle,
    required this.tableData,
  });
}

class ViolationRewardDetail extends StatefulWidget {
  const ViolationRewardDetail({super.key});

  @override
  State<ViolationRewardDetail> createState() => _ViolationRewardDetailState();
}

class _ViolationRewardDetailState extends State<ViolationRewardDetail> {
  final c = Get.find<EmployeeProfileController>();
  late final ViolationRewardArgs args;

  @override
  void initState() {
    super.initState();
    args = ViolationRewardArgs.from(Get.arguments);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (args.type == Type.reward) {
        c.getRewardDetail(args.id);
      } else {
        c.getDisciplineDetail(args.id);
      }
    });
  }

  VRDetailVM? _buildVM() {
    if (args.type == Type.reward) {
      final r = c.rewardDetail.value;
      if (r == null) return null;

      return VRDetailVM(
        appBarTitle: 'Chi tiết khen thưởng',
        dateText: r.rewardDate ?? '',
        tableTitle: 'Thông tin khen thưởng',
        tableData: FieldMocks.reward(r),
      );
    } else {
      final d = c.disciplineDetail.value;
      if (d == null) return null;

      return VRDetailVM(
        appBarTitle: 'Chi tiết vi phạm',
        dateText: d.decisionDate ?? '',
        tableTitle: 'Thông tin vi phạm',
        tableData: FieldMocks.discipline(d),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final vm = _buildVM();

      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBarWithHomeIcon(
          vm?.appBarTitle ?? (args.type == Type.reward ? 'Chi tiết khen thưởng' : 'Chi tiết vi phạm'),
          backgroundColor: AppColors.primary,
          borderRadius: BorderRadius.zero,
        ),
        body: c.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : (c.error.value != null)
            ? Center(child: Text('Lỗi: ${c.error.value}'))
            : (vm == null)
            ? const Center(child: Text('--'))
            : SingleChildScrollView(
          child: Column(
            children: [
              HeaderAppbar(controller: c, employeeId: args.employeeId),
              _buildDateRow(vm.dateText),
              CommonTableSimple(title: vm.tableTitle, data: vm.tableData),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDateRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 12.0, right: 12, top: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
          child: Row(
            children: [
              SvgPicture.asset(
                Assets.images.icons.icCalendar.path,
                width: _iconSize,
                height: _iconSize,
              ),
              const SizedBox(width: 12),
              Text(text.isEmpty ? '--' : text, style: TextStyles.text14),
            ],
          ),
        ),
      ),
    );
  }
}
