import 'package:base_getx/common/widget/bottom_sheet_date_time_picker_widget.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/dropdown_time_menu.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/widgets/progress_bar.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';


class DetailWorkRp extends StatefulWidget {
  const DetailWorkRp({super.key});
  @override
  State<DetailWorkRp> createState() => _DetailWorkRp();
}

class _DetailWorkRp extends State<DetailWorkRp> {
  DateTime? _fromDate;
  DateTime? _toDate;


  List<WorkCard> work = [
    const WorkCard(workName: 'Bảo dưỡng', total: 485, notDone: 0, doing: 64, done: 421, cancel: 0),
    const WorkCard(workName: 'Sửa chữa', total: 3126, notDone: 0, doing: 440, done: 2661, cancel: 25),
    const WorkCard(workName: 'Tổng số', total: 3626, notDone: 0, doing: 504, done: 3082, cancel: 25)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: const CustomAppBar('Báo cáo công việc'),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start ,
            children: [
              // const DropDownPlace(),
              const SizedBox(height: 15),

              DropDownTime(
                onChanged: (DateTime? start, DateTime? end) {
                  setState(() {
                    _fromDate = start;
                    _toDate = end;
                  });
                },
              ),
              const SizedBox(height: 15),

              ...work,

            ],
          ),
        ),
      ),
    );
  }

}


class WorkCard extends StatefulWidget  {
  const WorkCard({super.key, required this.workName, required this.total, required this.notDone, required this.doing, required this.done, required this.cancel});
  final String workName;
  final int total;
  final int notDone;
  final int doing;
  final int done;
  final int cancel;
  @override
  State<WorkCard> createState() => _WorkCardState();
}

class _WorkCardState extends State<WorkCard>  {

  @override
  Widget build(BuildContext context) {
    double progress = widget.total == 0
        ? 0
        : widget.done / widget.total;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical:10, horizontal: 15 ),
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            color:  Colors.white,
            boxShadow: [
              BoxShadow(
                color:  Colors.grey.withOpacity(0.1),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.workName,
                        style: TextStyles.title.copyWith(color: Color(0xFF8D2929))
                      ),
                      Text(widget.total.toString(),
                        style: TextStyles.title.copyWith(color: Color(0xFF737373), fontSize: 14),)
                    ]
                ),
                const SizedBox(height: 5,),
                ProgressBar(progress: progress),
                const SizedBox(height: 5,),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Chưa hoàn thành', style: TextStyles.caption2.copyWith(color: Color(0xFF737373)),),
                        Text(widget.notDone.toString(), style: TextStyles.caption.copyWith(color: Color(0xFF000000))),
                        Text('Đã hoàn thành', style: TextStyles.caption2.copyWith(color: Color(0xFF737373))),
                        Text(widget.done.toString(), style: TextStyles.caption.copyWith(color: Color(0xFF000000))),
                      ],
                    ),
                    const SizedBox(width: 15,),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Đang thực hiện', style: TextStyles.caption2.copyWith(color: Color(0xFF737373))),
                        Text(widget.doing.toString(), style: TextStyles.caption.copyWith(color: Color(0xFF000000))),
                        Text('Tạm dừng / hủy', style: TextStyles.caption2.copyWith(color: Color(0xFF737373))),
                        Text(widget.cancel.toString(), style: TextStyles.caption.copyWith(color: Color(0xFF000000))),
                      ],
                    )
                  ],
                ),
              ]
          ),
        ),
        const SizedBox(height: 10,)
      ],
    );
  }

}