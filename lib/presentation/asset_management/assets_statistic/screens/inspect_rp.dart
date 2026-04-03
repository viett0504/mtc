import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/asset_report/inspect_report/inspect_model.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/controller/asset_statistic_controller.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/bar_chart.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/commom_dropdown.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/dropdown_time_menu.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/pie_chart.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';


class Inspect extends StatefulWidget {
  const Inspect({super.key});

  @override
  State<Inspect> createState() => _InspectState();
}

class _InspectState extends State<Inspect> with AutomaticKeepAliveClientMixin {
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

  @override
  Widget build(BuildContext context) {
    final pieColors = [
      Color(0xFFFCAF63),
      Color(0xFFAD85FF),
      Color(0xFFFFD878),
      Color(0xFF6FCDCD),
      Color(0xFFFF829D),
    ];
    List<PieData> getPieDataResult(List<InspectResult?> resultList) {
      final resultNonNull = resultList.whereType<InspectResult>().toList();
      return List.generate(resultNonNull.length, (index) {
        final result = resultNonNull[index];
        return PieData(
          value: (result.amountTotal ?? 0).toDouble(),
          title: result.name ?? '---',
          color: pieColors[index % pieColors.length],
        );
      });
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
                      _controller.inspectDateFrom.value = start;
                      _controller.inspectDateTo.value = end;
                      _controller.getInspectData();
                    },
                  ),
                  const SizedBox(height:15),

                  Obx(() {
                    final units = _controller.inspect.value?.organizingUnits ?? [];

                    final dropDownItems = units
                        .map((e) => DropDownItem(name: e.name ?? '---', id: e.id))
                        .toList();

                    return CommonDropDown(
                      label: 'Đơn vị tổ chức',
                      items: dropDownItems,
                      onChanged: (int? unit) {
                        _controller.inspectUnit.value = unit?.toString() ?? '';
                        _controller.getInspectData();
                      },
                    );
                  }),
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
                              blurRadius:3,
                              offset: const Offset(0, 1) // Added const
                          )
                        ]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tổng số lượng theo loại kiểm tra',
                          style: TextStyles.title.copyWith(
                            color: const Color(0xFF737373),
                            fontSize: 12
                          ),
                        ),
                        const SizedBox(height: 5,),
                        Obx((){
                          return Text(_controller.totalInspect.toString(), style: TextStyles.title.copyWith(
                            fontWeight: FontWeight.w600,
                          ),);
                        }),
                        const SizedBox(height: 12,),
                        const Divider(
                          thickness: 1,
                          height: 1,
                          indent: 1,
                          endIndent: 10,
                          color: Color(0xFFE5E5EF),
                        ),
                        const SizedBox(height: 12,),
                        Obx(() {
                          final pieData = getPieDataResult(_controller.allInspectResult);

                          if (pieData.isEmpty) return const Center(child: Text("Không có dữ liệu"));

                          return BuildPieChart(data: pieData);
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15,),

                  Obx(() {
                    final data = _controller.chartDataInspect.value;

                    final maxRaw = data.map((e) => (e["value"] ?? 0) as int).reduce((a, b) => a > b ? a : b).toDouble();
                    final maxY = (maxRaw * 1.2).ceilToDouble();
                    return BuildBarChart(
                      chartData: data,
                      title: "Tổng số lượng theo nhiệm vụ kiểm tra",
                      maxY: maxY,
                    );
                  }),

                ]
            )
    );
  }
}