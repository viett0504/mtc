import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/presentation/in_out/in_out_controller.dart';
import 'package:base_getx/presentation/in_out/hour_edit/list_item_edit.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditInOutPage extends StatefulWidget {
  final InOut inOut;
  final String? typeCheckInOut;

  const EditInOutPage({super.key, required this.inOut, this.typeCheckInOut});

  @override
  State<EditInOutPage> createState() => _EditInOutPageState();
}

class _EditInOutPageState extends State<EditInOutPage> {
  final _controller = InOutController.call;

  @override
  void initState() {
    super.initState();
    final dt = widget.inOut.date.toDateTimeAll();
    if (dt != null) {
      _controller.setDateTimeHour(dt);
      _controller.setDateTimeUser(dt);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar('${widget.typeCheckInOut == 'check_in' ? 'Chỉnh sửa giờ vào' : 'Chỉnh sửa giờ ra'} '),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(
              height: 16,
            ),
            InOutEditItem(
              inOut: widget.inOut,
              typeCheckIn: widget.typeCheckInOut,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              offset: Offset(0, -2),
              blurRadius: 6,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: Row(
          children: [
            Expanded(
              child: ButtonWidget(
                title: 'Hủy',
                isActive: false,
                onPress: () async {
                  Get.back();
                },
              ),
            ),
            const SizedBox(
              width: 16,
            ),
            Expanded(
              child: ButtonWidget(
                title: 'Gửi',
                isActive: true,
                onPress: () async {
                  await _controller.createInOutEdit(type: widget.typeCheckInOut);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
