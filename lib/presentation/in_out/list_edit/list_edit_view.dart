import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/in_out/in_out.dart';
import 'package:base_getx/presentation/in_out/in_out_controller.dart';
import 'package:base_getx/presentation/in_out/list_edit/list_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ListEditView extends StatefulWidget {
  const ListEditView({super.key});

  @override
  State<ListEditView> createState() => _ListEditViewState();
}

class _ListEditViewState extends State<ListEditView> with AutomaticKeepAliveClientMixin {
  final _controller = InOutController.call;

  @override
  void initState() {
    _controller.getEditList();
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
          Text('Trạng thái', style: TextStyles.caption.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)
            ),
            child: Obx(() => DropdownButton<StateList>(
                value: _controller.stateList,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                isExpanded: true,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(16),
                style: TextStyles.caption.copyWith(color: Colors.black),
                isDense: true,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                items: StateList.values.map((e) =>
                    DropdownMenuItem<StateList>(
                        value: e,
                        child: Text(e.title)
                    )).toList(),
                onChanged: (stateList) {
                  _controller.setStateList(stateList ?? StateList.confirm);
                  _controller.getEditList(isRefresh: true);
                })
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
              child: Obx(() => SmartRefresher(
                controller: _controller.editListController,
                enablePullUp: true,
                header: const WaterDropHeader(),
                onRefresh: () {
                  _controller.getEditList(isRefresh: true);
                },
                onLoading: () {
                  _controller.getEditList();
                },
                child: ListView.builder(
                    itemCount: _controller.listEdit.length,
                    itemBuilder: (_, index) => EditItem(request: _controller.listEdit[index])
                ),
              )
          ))
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}