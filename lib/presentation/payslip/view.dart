import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/payslip/controller.dart';
import 'package:base_getx/presentation/payslip/widgets/daily_wage.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PayslipPage extends StatefulWidget {
  const PayslipPage({super.key});

  @override
  State<PayslipPage> createState() => _PayslipPageState();
}

class _PayslipPageState extends State<PayslipPage> with TickerProviderStateMixin {
  late final PayslipController _controller;

  @override
  void initState() {
    _controller = PayslipController();
    if (Get.isRegistered<PayslipController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar('Phiếu lương'),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: AppColors.background,
              child: const DailyWageView(),
            ),
          ),
        ],
      ),
    );
  }
}
