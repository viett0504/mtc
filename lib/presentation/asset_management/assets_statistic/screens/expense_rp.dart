import 'package:base_getx/presentation/asset_management/assets_statistic/controller/asset_statistic_controller.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/bar_chart.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/card_total.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/dropdown_time_menu.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/core/repository/asset_report_repo.dart';

class Expense extends StatefulWidget {
  const Expense({super.key});

  @override
  State<Expense> createState() => _ExpenseState();
}

class _ExpenseState extends State<Expense>   with AutomaticKeepAliveClientMixin {
  late AssetStatisticController _controller;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<AssetStatisticController>();
  }

  @override
  bool get wantKeepAlive => true;

  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {

    //Neu gia tien nho hon 10tr
    double getSmartMaxY(double value) {
      if (value == 0) return 100;

      int base;
      if (value < 500000) {
        base = 100000;
      } else if (value < 2000000) {
        base = 500000;
      } else {
        base = 1000000;
      }

      // Làm tròn lên theo base
      return (((value * 1.2) / base).ceil()) * base.toDouble();
    }


    return SingleChildScrollView(
            padding: const EdgeInsets.all(15),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropDownTime(
                    onChanged: (DateTime? start, DateTime? end) {
                      setState(() {
                        _fromDate = start;
                        _toDate = end;
                      });
                      _controller.expenseDateFrom.value = start;
                      _controller.expenseDateTo.value = end;
                      _controller.getDataExpense();
                    },
                  ),
                  const SizedBox(height:15),

                  Container(
                    padding: const EdgeInsets.all(12),
                    width: double.infinity,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 3,
                              offset: const Offset(0, 1)
                          )
                        ]
                    ),
                    child:  Obx(()  {
                      return CardTotal(title: 'Tổng chi phí', totalAmount: _controller.totalExpense.value , describe: 'Chi phí theo từng đơn vị',);
                    }
                    ),
                  ),
                  const SizedBox(height: 10,),

                  Obx(() {
                    final chartData = _controller.chartDataExpense.value;
                    if (chartData.isEmpty)  {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'Không có dữ liệu',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      );
                    }
                  final maxRaw = chartData.map((e) => (e['value'] as num).toDouble()).reduce((a, b) => a > b ? a : b);
                    return BuildBarChart(
                      chartData: chartData,
                      title: 'Biểu đồ chi phí',
                      maxY: getSmartMaxY(maxRaw),
                    );
                  }),
                ],
            ),
    );
  }
}

