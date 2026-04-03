import 'package:base_getx/common/widget/common_date_range_picker_widget.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/payment_request/widgets/many_search_app_bar.dart';
import 'package:base_getx/presentation/payment_request/widgets/payment_list.dart';
import 'package:base_getx/presentation/payment_request/list_request/list_request_controller.dart';
import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:base_getx/utils/extensions/num_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaymentRequestPage extends StatefulWidget {
  final bool? isMyRequest;

  const PaymentRequestPage({
    super.key,
    this.isMyRequest = true,
  });

  @override
  State<PaymentRequestPage> createState() => _PaymentRequestPageState();
}

class _PaymentRequestPageState extends State<PaymentRequestPage> {
  final PaymentRequestController controller = Get.put(PaymentRequestController());

  @override
  void initState() {
    super.initState();
    controller.init(widget.isMyRequest ?? true);
  }

  @override
  void dispose() {
    controller.onDispose();
    super.dispose();
  }

  void _showPaymentCompanyBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Obx(() {
          final selected = controller.paymentCompany.value;
          return ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: const Text('Tất cả', style: TextStyles.text14),
                onTap: () {
                  controller.selectCompanyRaw(null);
                  Navigator.pop(context);
                },
                selected: selected.isEmpty,
                selectedTileColor: AppColors.primary.withOpacity(0.1),
              ),
              ...controller.companyRaw.map((m) {
                final code = (m['code'] ?? '').toString();
                final name = (m['name'] ?? '').toString();
                return ListTile(
                  title: Text(name, style: TextStyles.text14),
                  onTap: () {
                    controller.selectCompanyRaw(m);
                    Navigator.pop(context);
                  },
                  selected: selected == code,
                  selectedTileColor: AppColors.primary.withOpacity(0.1),
                );
              }),
            ],
          );
        });
      },
    );
  }

  void _showStatusBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Obx(() {
          final selected = controller.paymentStatus.value;
          return ListView(
            shrinkWrap: true,
            children: [
              ...controller.statusRaw.map((m) {
                final key = (m['key'] ?? '').toString();
                final name = (m['name'] ?? '').toString();

                return ListTile(
                  title: Text(name, style: TextStyles.text14),
                  onTap: () {
                    controller.selectStatusRaw(m);
                    Navigator.pop(context);
                  },
                  selected: selected == key,
                  selectedTileColor: AppColors.primary.withOpacity(0.1),
                );
              }),
              ListTile(
                title: const Text('Tất cả', style: TextStyles.text14),
                onTap: () {
                  controller.selectStatusRaw(null);
                  Navigator.pop(context);
                },
                selected: selected.isEmpty,
                selectedTileColor: AppColors.primary.withOpacity(0.1),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const ManySearchAppBar(
        'Danh sách đề nghị thanh toán',
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 10),
            child: Column(
              children: [
                // Search widget - luôn hiển thị
                ImprovedSearchWidget(
                  searchHintText: 'Tìm kiếm đề nghị thanh toán',
                  onSearch: (query) {
                    print('Search query: $query'); // Debug
                    controller.onSearchChanged(query);
                  },
                ),
                const SizedBox(height: 16),

                // Date range picker
                Obx(
                  () => CommonDateRangePicker(
                    initialStartDate: controller.selectedStartDate!,
                    initialEndDate: controller.selectedEndDate!,
                    onDateChanged: (DateTime start, DateTime end) {
                      controller.setSelectedStartDate(start);
                      controller.setSelectedEndDate(end);
                      controller.refreshList();
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Dropdown filters
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              'Trạng thái',
                              style: TextStyles.caption2.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showStatusBottomSheet(context),
                            child: Obx(() {
                              final selectedKey = controller.paymentStatus.value;
                              String display = 'Tất cả';
                              if (selectedKey != '') {
                                final match = controller.statusRaw.firstWhereOrNull(
                                  (m) => (m['key'] as String? ?? '') == selectedKey,
                                );
                                if (match != null) {
                                  display = (match['name'] ?? '').toString();
                                }
                              }

                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        display,
                                        style: TextStyles.text14,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const Icon(Icons.arrow_drop_down, size: 24),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              'Công ty',
                              style: TextStyles.caption2.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showPaymentCompanyBottomSheet(context),
                            child: Obx(() {
                              final selected = controller.paymentCompany.value;
                              String display = 'Tất cả';
                              if (selected != '') {
                                final match = controller.companyRaw.firstWhereOrNull(
                                  (m) => (m['code'] ?? '').toString() == selected,
                                );
                                if (match != null) {
                                  display = (match['name'] ?? '').toString();
                                }
                              }
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        display,
                                        style: TextStyles.text14,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const Icon(Icons.arrow_drop_down, size: 24),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Multi-select info
                Obx(() {
                  if (!controller.isMultiSelectMode.value) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            text: 'Đã chọn ',
                            style: TextStyles.text14.copyWith(
                              color: AppColors.darkText,
                            ),
                            children: <TextSpan>[
                              TextSpan(
                                text: '${controller.selectedCount}',
                                style: TextStyles.text14.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(
                                text: ' phiếu',
                                style: TextStyles.text14.copyWith(
                                  color: AppColors.darkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            controller.selectAll(controller.filteredModels);
                          },
                          child: const Text(
                            'Chọn tất cả',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 12),

                // List
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (controller.filteredModels.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Không có dữ liệu',
                              style: TextStyles.text14.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return PaymentList(
                      controller: controller,
                      payments: controller.filteredModels,
                      isMyRequest: widget.isMyRequest ?? true,
                    );
                  }),
                ),
              ],
            ),
          ),
          Obx(() {
            if (!controller.isMultiSelectMode.value || !controller.isApprovingStatus) {
              return const SizedBox.shrink();
            }
            return Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF288300),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tổng số tiền đề nghị:',
                        style: TextStyles.text14.copyWith(
                          color: AppColors.lightText,
                        ),
                      ),
                      Text(
                        controller.totalMoneyOfManyRequest.value.toCurrencyStr(),
                        style: TextStyles.text14.copyWith(
                          color: AppColors.lightText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: Obx(() {
        if (!controller.isMultiSelectMode.value) {
          return const SizedBox.shrink();
        }

        return Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ButtonWidget(
            isActive: true,
            title: 'Duyệt',
            onPress: () {
              controller.multiplePaymentApproved();
            },
          ),
        );
      }),
    );
  }
}
