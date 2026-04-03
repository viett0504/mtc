import 'dart:io';
import 'package:base_getx/common/widget/common_base64_viewer.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/payment_request/payment_request_detail_model.dart';
import 'package:base_getx/core/repository/payment_request_repo.dart';
import 'package:base_getx/presentation/payment_request/detail_request/detail_request_controller.dart';
import 'package:base_getx/presentation/payment_request/detail_request/widget/timeline.dart';
import 'package:base_getx/presentation/payment_request/widgets/file_box.dart';
import 'package:base_getx/presentation/payment_request/widgets/infor_box.dart';
import 'package:base_getx/presentation/payment_request/widgets/invoice_detail.dart';
import 'package:base_getx/presentation/payment_request/widgets/item_invoice.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/utils/extensions/num_extension.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:timeline_tile/timeline_tile.dart';

class DetailRequestPage extends StatefulWidget {
  const DetailRequestPage({super.key});

  @override
  State<DetailRequestPage> createState() => _DetailRequestPageState();
}

class _DetailRequestPageState extends State<DetailRequestPage> {
  late PaymentRequestDetailController controller;
  late dynamic args;
  late bool? isMyRequest;

  @override
  void initState() {
    super.initState();
    args = Get.arguments;
    controller = PaymentRequestDetailController(repository: PaymentRequestRepository())..setUID();
    isMyRequest = args['isMyRequest'];
    // print('isMyRequest');
    // print(args['system_registry_id']);
    // print(isMyRequest);
    if (args == null || args['id'] == null || args['system_registry_id'] == null) {
      Future.microtask(() {
        Get.snackbar('Lỗi', 'Không có thông tin chi tiết');
        Get.back();
      });
    } else {
      final int id = args['idPaymentRequest'];
      final int approverId = args['id'];
      final int systemRegistryId = args['system_registry_id'];
      controller.fetchPaymentRequestDetail(approverId: approverId, id: id, systemRegistryId: systemRegistryId);
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Không có';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String formatCurrency(int? amount) {
    if (amount == null) return '0';
    return NumberFormat('#,###', 'vi_VN').format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final RxSet<int> expandedInvoiceIndexes = <int>{}.obs;
    return Scaffold(
      appBar: const CustomAppBar('Chi tiết phiếu thanh toán'),
      backgroundColor: const Color(0xFFF4F6F8),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.error.value != null) {
                return Center(child: Text("Lỗi: ${controller.error.value}"));
              }

              final item = (controller.paymentRequestDetail.value?.paymentRequestsDetails?.isNotEmpty ?? false)
                  ? controller.paymentRequestDetail.value!.paymentRequestsDetails!.first
                  : null;

              if (item == null) {
                return const Center(child: Text("Không có dữ liệu"));
              }

              final files = item.file ?? [];

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Thông tin chung', style: TextStyles.title),
                    const SizedBox(height: 10),
                    InfoBox(
                      title: 'Số đề nghị',
                      value: item.name ?? 'Không có số',
                    ),
                    InfoBox(
                      title: 'Trạng thái',
                      widget: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: getBackgroundColor(item.state?.key),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.state?.value ?? '',
                          style: TextStyle(
                            color: getTextColor(item.state?.key),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    InfoBox(
                      title: 'Người đề nghị',
                      value: item.userRequest?.name ?? '---',
                    ),
                    InfoBox(
                      title: 'Bộ Phận',
                      value: item.department?.name ?? '---',
                    ),
                    InfoBox(
                      title: 'Ngày đề nghị',
                      value: formatDate(item.requestDate),
                    ),
                    InfoBox(
                      title: 'Loại thanh toán',
                      value: item.paymentType?.value ?? '',
                    ),
                    InfoBox(
                      title: 'Đối tác',
                      value: item.partnerId?.name ?? '',
                    ),
                    InfoBox(
                      title: 'Phương thức thanh toán',
                      value: item.paymentMethod?.value ?? '',
                    ),
                    InfoBox(
                      title: 'Tiền tệ',
                      value: item.currencyId?.name ?? '',
                    ),
                    InfoBox(title: 'Nội dung', value: item.note ?? '---'),
                    InkWell(
                      onTap: () {
                        showApproverPopup(context);
                      },
                      child: const InfoBox(
                        title: 'Danh sách người phê duyệt',
                        value: '',
                        widget: Icon(Icons.arrow_forward_ios_rounded),
                      ),
                    ),
                    Column(
                      children: files.map((file) {
                        return Obx(() {
                          final progress = controller.downloadProgress[file.id ?? 0];

                          return FileBox(
                            fileName: file.name ?? 'Unknown File',
                            fileSizeInBytes: file.fileSizeInBytes,
                            progress: progress,
                            onTap: () async {
                              final path = await file.getTempFilePath(); // 👈 Chờ Future
                              if (path == null || !File(path).existsSync()) {
                                EasyLoading.showToast(
                                  'File không tồn tại',
                                  toastPosition: EasyLoadingToastPosition.center,
                                );
                                return;
                              }
                              Get.to(
                                () => CommonBase64Viewer(
                                  filePath: path,
                                  fileName: file.name ?? '',
                                ),
                              );
                            },
                          );
                        });
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    const Text('Hoá đơn', style: TextStyles.title),
                    const SizedBox(height: 5),
                    ...List.generate(item.accountMoves?.length ?? 0, (index) {
                      final move = item.accountMoves![index];
                      final isExpanded = expandedInvoiceIndexes.contains(index);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            ItemInvoice(
                              title: move.name ?? '/',
                              isExpanded: isExpanded,
                              onToggle: () {
                                if (isExpanded) {
                                  expandedInvoiceIndexes.remove(index);
                                } else {
                                  expandedInvoiceIndexes.add(index);
                                }
                              },
                            ),
                            if (isExpanded) ...[
                              InvoiceDetail(
                                content: 'Ngày hoá đơn',
                                data: formatDate(move.invoiceDate),
                              ),
                              InvoiceDetail(
                                content: 'Tiền đề nghị',
                                data: move.requestAmount?.toDouble().toCurrencyStr() ?? '',
                              ),
                              InvoiceDetail(
                                content: 'Đã thanh toán',
                                data: move.paidAmount?.toDouble().toCurrencyStr() ?? '',
                              ),
                              InvoiceDetail(
                                content: 'Tổng hoá đơn',
                                data: move.totalAmount?.toDouble().toCurrencyStr() ?? '',
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFF8D2929)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Tổng hoá đơn'),
                              Text(
                                item.total?.totalAmount?.toDouble().toCurrencyStr() ?? '',
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Tổng tiền đã thanh toán'),
                              Text(
                                item.total?.totalPaid?.toDouble().toCurrencyStr() ?? '',
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Tổng tiền đề xuất thanh toán'),
                              Text(
                                item.total?.totalPaymentProposed?.toDouble().toCurrencyStr() ?? '',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TimelineWidget(
                        messages:
                            controller.paymentRequestDetail.value?.paymentRequestsDetails?.firstOrNull?.messageIds ??
                                [],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: Obx(() {
        final item = controller.paymentRequestDetail.value?.paymentRequestsDetails?.isNotEmpty == true
            ? controller.paymentRequestDetail.value!.paymentRequestsDetails!.first
            : null;
        if (item == null) {
          return const SizedBox.shrink();
        }

        final loggedInUserId = controller.userId;
        final requestUid = item.uid;

        bool showActionButtons = false;

        if (requestUid is int) {
          showActionButtons = loggedInUserId == requestUid;
        } else if (requestUid is List) {
          showActionButtons = requestUid!.contains(loggedInUserId.value);
        }
        final isActionableState =
            item.paymentApproved?.any((p) => p.state?.key == 'pending' || p.state?.key == 'approving') ?? false;

        if (showActionButtons && isActionableState) {
          String? getActionValue(List<ActionItem>? actions, String key) {
            if (actions == null) return null;
            try {
              return actions.firstWhere((action) => action.key == key).value;
            } catch (e) {
              return null;
            }
          }

          final approveActionValue = getActionValue(item.action, 'duyet');
          final cancelActionValue =
              (isMyRequest ?? true) ? getActionValue(item.action, 'huy') : getActionValue(item.action, 'tu_choi');

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  offset: Offset(0, -2),
                  blurRadius: 6,
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ButtonWidget(
                    title: (isMyRequest ?? true) ? 'Hủy' : 'Từ chối',
                    isActive: false,
                    onPress: () {
                      if (isMyRequest ?? true) {
                        controller.paymentApprove(
                          args['id'],
                          args['idPaymentRequest'],
                          cancelActionValue,
                          args['companyId'],
                          reason: '',
                        );
                      } else {
                        CustomDialog.showInputDialog(
                          context,
                          title: 'Lý do huỷ',
                          hint: 'Nhập lý do huỷ',
                          canEmpty: false,
                          negativeAction: () => Navigator.pop(context),
                          positiveAction: (reason) async {
                            await controller.rejectPaymentApprove(
                              args['id'],
                              args['companyId'],
                              reason: reason,
                            );
                            await Future.delayed(const Duration(milliseconds: 500));
                          },
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                !(isMyRequest ?? true)
                    ? Expanded(
                        child: ButtonWidget(
                          title: 'Duyệt',
                          isActive: true,
                          onPress: () async {
                            if (approveActionValue != null) {
                              await controller.paymentApprove(
                                args['id'],
                                args['idPaymentRequest'],
                                approveActionValue,
                                args['companyId'],
                              );
                            } else {
                              EasyLoading.showToast(
                                'Lỗi',
                                toastPosition: EasyLoadingToastPosition.center,
                              );
                            }
                          },
                        ),
                      )
                    : const SizedBox(),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      }),
    );
  }

  Widget Approver() {
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 16),
      padding: const EdgeInsets.only(left: 16, right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Danh sách người phê duyệt',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.paymentRequestDetail.value?.paymentRequestsDetails?.first.paymentApproved?.length,
            itemBuilder: (context, index) {
              final approvedList = controller.paymentRequestDetail.value?.paymentRequestsDetails?.first.paymentApproved;
              final item = approvedList?[index];
              return ((approvedList?.length ?? 0) > 0)
                  ? TimelineTile(
                      alignment: TimelineAlign.start,
                      lineXY: 0.4,
                      beforeLineStyle: LineStyle(
                        color: getColor(item?.state?.key ?? ''),
                        thickness: 1,
                      ),
                      afterLineStyle: LineStyle(
                        color: getColor(item?.state?.key ?? ''),
                        thickness: 1,
                      ),
                      indicatorStyle: IndicatorStyle(
                        color: getColor(item?.state?.key ?? ''),
                        width: 10,
                        height: 10,
                      ),
                      isFirst: index == 0,
                      isLast: index == (approvedList?.length ?? 0) - 1,
                      endChild: Container(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          ' ${item?.state?.value} - ${item?.name}',
                          style: TextStyle(
                            fontWeight: FontWeight.w300,
                            color: getColor(item?.state?.key ?? ''),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox();
            },
          ),
        ],
      ),
    );
  }

  Color getColor(String key) {
    switch (key) {
      case 'waiting':
        return Colors.grey;
      case 'pending':
        return Colors.amber;
      case 'approved':
        return Colors.blue;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void showApproverPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Approver(),
      ),
    );
  }

  Color getBackgroundColor(String? state) {
    switch (state?.toLowerCase()) {
      case 'daft':
        return const Color(0xFFF1F1F1);
      case 'approving':
        return const Color(0xFFFFE599);
      case 'approved':
      case 'paid':
        return const Color(0xFF2E7D32);
      case 'rejected':
        return const Color(0xFFfeeceb);
      default:
        return const Color(0xFFEFEFEF);
    }
  }

  Color getTextColor(String? state) {
    switch (state?.toLowerCase()) {
      case 'daft':
        return const Color(0xFFABABAB);
      case 'approving':
        return const Color(0xFFDEA500);
      case 'approved':
      case 'paid':
        return const Color(0xFFb0e799);
      case 'rejected':
        return const Color(0xFFD32F2F);
      default:
        return const Color(0xFFa7a7a7);
    }
  }
}
