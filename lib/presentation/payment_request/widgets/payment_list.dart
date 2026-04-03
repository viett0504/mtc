import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/payment_request/payment_request_model.dart';
import 'package:base_getx/presentation/payment_request/detail_request/detail_request_page.dart';
import 'package:base_getx/presentation/payment_request/list_request/list_request_controller.dart';
import 'package:base_getx/utils/extensions/num_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PaymentList extends StatelessWidget {
  final List<PaymentRequestElement> payments;
  final bool isMyRequest;
  final PaymentRequestController controller;

  const PaymentList({
    super.key,
    required this.controller,
    required this.payments,
    required this.isMyRequest,
  });

  @override
  Widget build(BuildContext context) {
    // final filteredPayments = controller.paymentStatus.value.isEmpty
    //     ? payments
    //     : payments.where((p) {
    //   final state = p.state?.key?.toLowerCase() ?? '';
    //   return state == controller.paymentStatus.value.toLowerCase();
    // }).toList();
    return SmartRefresher(
      controller: controller.listController,
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: () => controller.refreshList(),
      onLoading: () => controller.loadMore(),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: payments.length,
        // itemCount: filteredPayments.length,
        itemBuilder: (context, index) {
          final payment = payments[index];
          // final payment = filteredPayments[index];

          final requestDate = payment.requestDate.toString();
          final stateKey = payment.state?.key ?? '';
          final messageApprovalActivity =
              payment.messageApprovalActivity ?? '';
          final stateValue = payment.state?.value ?? '';
          final partner = payment.partner?.name ?? '';
          final note = payment.note ?? '';
          final totalMoney =
              payment.totalPaymentProposed?.toCurrencyStr() ?? '';

          return Obx(() {
            final isMultiSelect = controller.isMultiSelectMode.value;
            final isSelected =
            controller.selectedIds.contains(payment.id?.toString());

            final Color cardColor =
            isSelected ? const Color(0xFFFFF7E6) : Colors.white;
            final BorderSide borderSide = isSelected
                ? const BorderSide(color: Color(0xFFC53232), width: 1.5)
                : BorderSide.none;

            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                if (isMultiSelect) {
                  controller.toggleSelect(payment);
                  return;
                }
                await Get.toNamed(
                  Routes.detailRequestPage,
                  arguments: {
                    'id': payment.id ?? 0,
                    'system_registry_id':
                    payment.systemRegistryId ?? 0,
                    'idPaymentRequest':
                    payment.paymentRequest?.id ?? 0,
                    'isMyRequest': isMyRequest,
                  },
                );
              },
              onLongPress: () {
                // Ấn & giữ: bật chế độ chọn nhiều
                if ( controller.isApprovingStatus) {
                  controller.startMultiSelect(payment);
                }
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 4),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: borderSide,
                  ),
                  color: cardColor,
                  elevation: isSelected ? 0 : 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/images/Badge.png',
                          height: 50,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                payment.name ?? '',
                                style: TextStyles.caption2,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Số tiền đề nghị:',
                                style: TextStyles.caption2
                                    .copyWith(fontSize: 12),
                              ),
                              Text(
                                totalMoney,
                                style: TextStyles.caption2
                                    .copyWith(fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Đối tác: $partner',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF737373),
                                  fontSize: 12,
                                  fontFamily: Fonts.lexend,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Nội dung: $note',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF737373),
                                  fontSize: 12,
                                  fontFamily: Fonts.lexend,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Ngày đề nghị: ${requestDate.isNotEmpty ? DateFormatterUtil.formatYMD(requestDate) : ''}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF737373),
                                  fontSize: 12,
                                  fontFamily: Fonts.lexend,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                messageApprovalActivity,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF737373),
                                  fontSize: 12,
                                  fontFamily: Fonts.lexend,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: stateKey.isNotEmpty
                                ? getBackgroundColor(stateKey)
                                : null,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            stateValue,
                            style: TextStyle(
                              color: getTextColor(stateKey),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Color getBackgroundColor(String? state) {
    switch (state?.toLowerCase()) {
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
