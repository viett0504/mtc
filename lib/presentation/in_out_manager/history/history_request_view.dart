import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/presentation/in_out_manager/in_out_manager_controller.dart';
import 'package:base_getx/presentation/in_out_manager/history/history_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class HistoryRequestView extends StatefulWidget {
  const HistoryRequestView({super.key});

  @override
  State<HistoryRequestView> createState() => _HistoryRequestViewState();
}

class _HistoryRequestViewState extends State<HistoryRequestView> with AutomaticKeepAliveClientMixin {
  final _controller = InOutManagerController.call;

  @override
  void initState() {
    _controller.getHistories();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Trạng thái', style: TextStyles.caption2),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Obx(
              () => DropdownButton<StateList>(
                value: _controller.stateList,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                isExpanded: true,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(16),
                style: TextStyles.caption.copyWith(color: Colors.black),
                isDense: true,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                items: StateList.values
                    .map(
                      (e) => DropdownMenuItem<StateList>(
                        value: e,
                        child: Text(e.title),
                      ),
                    )
                    .toList(),
                onChanged: (stateList) {
                  _controller.setStateList(stateList ?? StateList.confirm);
                  _controller.getHistories(isRefresh: true);
                },
              ),
            ),
          ),
          Expanded(
            child: Obx(
              () => SmartRefresher(
                controller: _controller.historyController,
                enablePullUp: true,
                header: const WaterDropHeader(),
                onRefresh: () {
                  _controller.getHistories(isRefresh: true);
                },
                onLoading: () {
                  _controller.getHistories();
                },
                child: ListView.builder(
                  itemCount: _controller.histories.length,
                  itemBuilder: (_, index) => HistoryIem(request: _controller.histories[index]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
