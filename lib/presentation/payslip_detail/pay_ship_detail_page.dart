import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/presentation/payslip_detail/widgets/payslip_view.dart';
import 'package:base_getx/presentation/payslip_detail/widgets/tax_finalization_view.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';

class PayslipDetailPage extends StatefulWidget {
  final int? id;
  const PayslipDetailPage({super.key, this.id});

  @override
  State<PayslipDetailPage> createState() => _PayslipPageState();
}

class _PayslipPageState extends State<PayslipDetailPage> with TickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar('Chi tiết phiếu lương'),
      body: Column(
        children: [
          TabBar(
            tabs: const [
              Tab(text: 'Phiếu lương'),
              Tab(text: 'Quyết toán thuế'),
            ],
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
          ),
          Expanded(
            child: Container(
              color: AppColors.background,
              child: TabBarView(
                controller: _tabController,
                children: [
                  PayslipView(
                    id: widget.id,
                  ),
                  const TaxFinalizationView(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
