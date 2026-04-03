import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/presentation/in_out_manager/in_out_manager_controller.dart';
import 'package:base_getx/presentation/in_out_manager/my_request/request_item.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class RequestInOutPage extends StatefulWidget {
  final bool? isMyRequest;
  const RequestInOutPage({super.key, this.isMyRequest});

  @override
  State<RequestInOutPage> createState() => _RequestInOutPageState();
}

class _RequestInOutPageState extends State<RequestInOutPage> with AutomaticKeepAliveClientMixin {
  late InOutManagerController _controller;

  @override
  void initState() {
    _controller = InOutManagerController();
    if (Get.isRegistered<InOutManagerController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getMyRequests(isMyRequest: widget.isMyRequest ?? true);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar((widget.isMyRequest ?? true) ? 'Danh sách của tôi' : 'Danh sách duyệt'),
      body: Padding(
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
                    _controller.getMyRequests(isMyRequest: widget.isMyRequest ?? true, isRefresh: true);
                  },
                ),
              ),
            ),
            Expanded(
              child: Obx(
                () => SmartRefresher(
                  controller: _controller.myRequestController,
                  enablePullUp: true,
                  header: const WaterDropHeader(),
                  onRefresh: () {
                    _controller.getMyRequests(isRefresh: true, isMyRequest: widget.isMyRequest ?? true);
                  },
                  onLoading: () {
                    _controller.getMyRequests(isMyRequest: widget.isMyRequest ?? true);
                  },
                  child: ListView.builder(
                    itemCount: _controller.myRequests.length,
                    itemBuilder: (_, index) {
                      return RequestItem(
                        request: _controller.myRequests[index],
                        isMyRequest: widget.isMyRequest,
                        onRefused: (reason) async {
                          (widget.isMyRequest ?? true)
                              ? await _controller.cancelRequestInOut(_controller.myRequests[index].id, reason)
                              : await _controller.refuseRequest(_controller.myRequests[index].id, reason);
                          if (context.mounted) {
                            CustomSnackbar.showCustomSnackBar(
                              context,
                              (widget.isMyRequest ?? true) ? 'Đơn sửa đã bị hủy' : 'Đơn sửa đã bị từ chối',
                              SnackbarType.success,
                            );
                          }
                          _controller.getMyRequests(isRefresh: true, isMyRequest: widget.isMyRequest ?? false);
                        },
                        onApproved: () async {
                          //Duyệt đơn
                          try {
                            final ResponseData<dynamic> response =
                                await _controller.approveRequest(_controller.myRequests[index].id);
                            if (response.error == null) {
                              if (context.mounted) {
                                CustomSnackbar.showCustomSnackBar(
                                  context,
                                  'Duyệt đơn thành công',
                                  SnackbarType.success,
                                );
                              }
                              _controller.getMyRequests(isRefresh: true, isMyRequest: widget.isMyRequest ?? false);
                            } else {
                              final errorMessage = response.error?.data?.message ?? 'Duyệt đơn thất bại';
                              if (context.mounted) {
                                CustomSnackbar.showCustomSnackBar(
                                  context,
                                  errorMessage,
                                  SnackbarType.error,
                                );
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              CustomSnackbar.showCustomSnackBar(context, 'Duyệt đơn thất bại', SnackbarType.error);
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
