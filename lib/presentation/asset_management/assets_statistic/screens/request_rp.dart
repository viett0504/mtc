import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/asset_report/request_report/request_model.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/controller/asset_statistic_controller.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/bar_chart.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/commom_dropdown.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/dropdown_time_menu.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/pie_chart.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';


class RequestReport extends StatefulWidget {
  const RequestReport({super.key});

  @override
  State<RequestReport> createState() => _RequestReportState();
}

class _RequestReportState extends State<RequestReport> with AutomaticKeepAliveClientMixin {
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

  final pieColors = [
    Color(0xFFFCAF63),
    Color(0xFFAD85FF),
    Color(0xFFFFD878),
    Color(0xFF6FCDCD),
    Color(0xFFFF829D),
  ];

  List<PieData> getPieDataFromResult(List<ResultRequest?> resultList) {
    final resultNonNull = resultList.whereType<ResultRequest>().toList();
    return List.generate(resultNonNull.length, (index) {
      final result = resultNonNull[index];
      return PieData(
        value: (result.amountTotal ?? 0).toDouble(),
        title: result.name ?? '---',
        color: pieColors[index % pieColors.length],
      );
    });
  }
  @override
  Widget build(BuildContext context) {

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
                      _controller.requestDateFrom.value = start;
                      _controller.requestDateTo.value = end;
                      _controller.getRequestData();
                    },
                  ),
                  const SizedBox(height:15),

                  Obx(() {
                    final dropDownItems = _controller.organizingUnits
                        .map((e) => DropDownItem(name: e.name ?? '---', id: e.id))
                        .toList();

                    return CommonDropDown(
                      label: 'Đơn vị tổ chức',
                      items: dropDownItems,
                      onChanged: (int? unit) {
                        _controller.requestUnit.value = unit?.toString() ?? '';
                        _controller.getRequestData();
                      },
                    );
                  }),
                  const SizedBox(height:15),

                  Obx(() {
                    final dropDownItems = _controller.organizingLocations
                        .map((e) => DropDownItem(name: e.name ?? '---', id: e.id))
                        .toList();

                    return CommonDropDown(
                      label: 'Vị trí',
                      items: dropDownItems,
                      onChanged: (int? locationId) {
                        _controller.requestLocation.value = locationId?.toString() ?? '';
                        _controller.getRequestData();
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
                              offset: const Offset(0, 1)
                          )
                        ]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tổng số lượng theo yêu cầu',
                          style: TextStyles.title.copyWith(
                              color: const Color(0xFF737373),
                              fontSize: 12
                          ),
                        ),
                        const SizedBox(height: 5,),
                        Obx(()=>Text(_controller.totalRequest.toString(), style: TextStyles.title.copyWith(
                          fontWeight: FontWeight.w600,
                        ),)),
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
                          final pieData = getPieDataFromResult(_controller.allReportResult);

                          if (pieData.isEmpty) return const Center(child: Text("Không có dữ liệu"));

                          return BuildPieChart(data: pieData);
                        })
                      ],
                    ),
                  ),
                  const SizedBox(height: 15,),

                  Obx(() {
                    final data = _controller.chartDataRequest.value;

                    // final maxRaw = data.map((e) => (e["value"] ?? 0) as int).reduce((a, b) => a > b ? a : b).toDouble();
                    // final maxY = (maxRaw * 1.2).ceilToDouble();
                    return BuildBarChart(
                      chartData: data,
                      title: "Tổng số lượng theo yêu cầu",
                    );
                  }),
                ]
            ),
    );
  }
}