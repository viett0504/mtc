import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/controller/asset_statistic_controller.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/commom_dropdown.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/dropdown_time_menu.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/progress_bar.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class MaintenanceRp extends StatefulWidget {
  const MaintenanceRp({super.key});
  @override
  State<MaintenanceRp> createState() => _MaintenanceRp();
}

class _MaintenanceRp extends State<MaintenanceRp> with AutomaticKeepAliveClientMixin {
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
    return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start ,
            children: <Widget>[
              Obx(() {
                final dropDownItems = _controller.units
                    .map((e) => DropDownItem(name: e.name ?? '---', id: e.id))
                    .toList();

                return CommonDropDown(
                  label: 'Đơn vị tổ chức',
                  items: dropDownItems,
                  onChanged: (int? unit) {
                    _controller.maintenanceUnit.value = unit?.toString() ?? '';
                    _controller.getMaintenanceData();
                  },
                );
              }),
              const SizedBox(height: 15),

              DropDownTime(
                onChanged: (DateTime? start, DateTime? end) {
                  setState(() {
                    _fromDate = start;
                    _toDate = end;
                  });
                  _controller.maintenanceDateFrom.value = start;
                  _controller.maintenanceDateTo.value = end;
                  _controller.getMaintenanceData();
                },
              ),
              const SizedBox(height: 15),

              Obx(() => container1(per1: _controller.percentScheduledWork.value.toInt() ?? 0, per2: (_controller.percentUnscheduledWork.toInt() ) ?? 0, per3: _controller.percentTotalWorkDone.toInt() , progressBar: (_controller.percentTotalWorkDone/100).toDouble(),),),
              const SizedBox(height: 10,),
              Obx(() => Row(
                children: [
                  container2(value: _controller.allScheduledWork.toInt(), progressBar: (_controller.percentScheduledWorkDone/100).toDouble(), title: 'Công việc có kế hoạch', per: _controller.percentScheduledWorkDone.toInt(), color: 0xFF22C55E,),
                  const SizedBox(width: 5,),
                  container2(value: _controller.allUnscheduledWork.toInt(), progressBar: (_controller.percentUnscheduledWorkDone/100).toDouble(), title: 'Công việc không có kế hoạch', per: _controller.percentUnscheduledWorkDone.toInt(), color: 0xFF6B7280,),
                ],
              ),),
              const SizedBox(height: 10,),
              Obx(()
                =>  Row(
                  children: [
                    const container3(value: 0, title: 'Thời gian dừng máy',color: 0xFFF04438,),
                    const SizedBox(width: 10,),
                    container3(value: _controller.allWork.toInt(), title: 'Yêu cầu', color: 0xFFFFA62A,),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }
}



class container1 extends StatelessWidget {
    const container1({super.key, this.per1, this.per2, this.progressBar, this.per3});
    final int? per1;
    final int? per2;
    final double? progressBar;
    final int? per3;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      width: double.infinity,
      decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.5),
              blurRadius: 1,
              offset: Offset(0, 1),
            ),
          ],
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: Color(0xFF3B82F6), width: 5,),
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          )
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$per1% - $per2%',
              style: TextStyles.caption.copyWith(),
            ),
            const SizedBox(height: 10,),
            ProgressBar(progress: progressBar!),
            const SizedBox(height: 5,),
            Text('$per3% Hoàn thành',
              style: TextStyles.caption2.copyWith(
                fontSize: 12,
                color: const Color(0xFF737373),
              ),
            ),
            SizedBox(height: 8,),
            Container(
              alignment: Alignment.center,
              child: Text('Có kế hoạch & không kế hoạch',
                style: TextStyles.caption2.copyWith(
                  color: Color(0xFF3B82F6),
                ),
              ),
            ),
          ]
      ),
    );
  }
}

class container2 extends StatelessWidget {
  const container2({super.key, this.value, this.progressBar, this.per, this.title, this.color});
  final int? value;
  final double? progressBar;
  final int? per;
  final String? title;
  final int? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      width: MediaQuery.of(context).size.width *0.45,
      decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 1,
              offset: const Offset(0, 1),
            ),
          ],
          color: Colors.white,
          border: Border(
            top: BorderSide(color: color != null ? Color(color!) : Colors.grey, width: 5,),
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          )
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              alignment: Alignment.center,
              child: Text(
                value.toString(),
                style: TextStyles.caption.copyWith(),
              ),
            ),
            SizedBox(height: 10,),
            ProgressBar(progress: progressBar!),
            SizedBox(height: 5,),
            Text('$per% Hoàn thành',
              style: TextStyles.caption2.copyWith(
                fontSize: 12,
                color: const Color(0xFF737373),
              ),
            ),
            SizedBox(height: 8,),
            Container(
              alignment: Alignment.center,
              child: Text(
                splitTitleBy3Words(title!),
                textAlign: TextAlign.center,
                softWrap: true,
                maxLines: null,
                style: TextStyles.caption2.copyWith(
                  color: Color(0xFF3B82F6),
                ),
              ),
            ),
          ]
      ),
    );
  }
}

class container3 extends StatelessWidget {
  const container3({super.key, this.value, this.title, this.color});
  final int? value;
  final String? title;
  final int? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      width: MediaQuery.of(context).size.width *0.44,
      decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.5),
              blurRadius: 1,
              offset: Offset(0, 1),
            ),
          ],
          color: Colors.white,
          border: Border(
            top: BorderSide(color: color != null ? Color(color!) : Colors.grey, width: 5,),
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          )
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              alignment: Alignment.center,
              child: Text(
                value.toString(),
                style: TextStyles.caption.copyWith(fontSize: 24),
              ),
            ),
            SizedBox(height: 5,),
            Container(
              alignment: Alignment.center,
              child: Text(
                title!,
                textAlign: TextAlign.center,
                softWrap: true,
                maxLines: null,
                style: TextStyles.caption2.copyWith(
                  color: Color(0xFF3B82F6),
                ),
              ),
            ),
          ]
      ),
    );
  }
}

String splitTitleBy3Words(String title) {
  final words = title.split(' ');
  final buffer = StringBuffer();
  for (int i = 0; i < words.length; i += 3) {
    int end = (i + 3 < words.length) ? i + 3 : words.length;
    buffer.writeln(words.sublist(i, end).join(' '));
  }
  return buffer.toString().trim();
}