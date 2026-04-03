import 'package:base_getx/core/models/list_asset_detail/asset_detail_model.dart';
import 'package:base_getx/presentation/asset_management/assets_uptime_page/asset_uptime_detail/asset_uptime_detail_controller.dart';
import 'package:base_getx/presentation/asset_management/assets_uptime_page/asset_uptime_detail/widget/uptime_chart.dart';
import 'package:base_getx/presentation/asset_management/assets_uptime_page/asset_uptime_detail/widget/uptime_history_table.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AssetUptimeDetailPage extends StatelessWidget {
  final int assetId;

  const AssetUptimeDetailPage({super.key, required this.assetId});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetUptimeDetailController>(
      init: AssetUptimeDetailController(initialAssetId: assetId),
      builder: (controller) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: const Color(0xFFF6F7F9),
            appBar: const CustomAppBar('Chi tiết giờ hoạt động'),
            body: Obx(() {
              if (controller.assetDetail.value == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return AssetUptimeDetailBody(controller: controller);
            }),
          ),
        );
      },
    );
  }
}

class AssetUptimeDetailBody extends StatelessWidget {
  final AssetUptimeDetailController controller;

  const AssetUptimeDetailBody({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final AssetDetails currentAsset = controller.assetDetail.value!;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAssetInfoSection(currentAsset, controller),
            const SizedBox(height: 16),
            const Divider(
              color: Colors.grey,
              thickness: 0.2,
              height: 15,
            ),
            Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildUptimeHeader(currentAsset),
                  const SizedBox(height: 8),
                  controller.isUpdateFormVisible.value ? _buildUpdateForm(context) : const SizedBox.shrink(),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TabBar(
              controller: controller.tabController,
              labelColor: const Color(0xFF8D2929),
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: const Color(0xFF8D2929),
              indicatorWeight: 2.0,
              tabs: const [
                Tab(text: 'Lịch sử hoạt động'),
                Tab(text: 'Biểu đồ'),
              ],
            ),
            const SizedBox(height: 8),
            Obx(
              () => SizedBox(
                height: 400,
                child: TabBarView(
                  controller: controller.tabController,
                  children: [
                    UptimeHistoryTable(
                      uptimeHistory: controller.getFormattedUptimeHistory(),
                    ),
                    UptimeChart(
                      uptimeHistory: controller.getFormattedUptimeHistory(),
                      // unit: currentAsset.operatingIndex?.uomUnit ?? 'giờ',
                      unit: 'giờ',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetInfoSection(
    AssetDetails asset,
    AssetUptimeDetailController controller,
  ) {
    // final String unit = (asset.operatingIndex?.uomUnit ?? 'giờ').trim();
    // final String displayUnit = unit.isEmpty ? 'giờ' : unit;

    String lastUpdateDisplay = '--';
    if (controller.lastOperatingUpdateDate != null) {
      lastUpdateDisplay = DateFormat('dd/MM/yyyy').format(controller.lastOperatingUpdateDate!);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thông tin tài sản',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.name ?? '--',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8D2929),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    asset.donViSoHuuId ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Mã tài sản: ${asset.assetCode ?? '--'}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Cập nhật: $lastUpdateDisplay',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // Text(
                //   'Lũy kế: ${controller.latestAccumulatedValue.toInt()} $displayUnit',
                //   style: const TextStyle(
                //     fontSize: 14,
                //     color: Colors.black54,
                //     fontWeight: FontWeight.w600,
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUptimeHeader(AssetDetails asset) {
    // final String headerText =
    //     asset.operatingIndex?.name?.trim() ?? 'Giờ hoạt động';
    // final String displayHeaderText =
    //     headerText.isEmpty ? 'Giờ hoạt động' : headerText;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Text(
        //   displayHeaderText,
        //   style: const TextStyle(
        //     fontSize: 16,
        //     fontWeight: FontWeight.bold,
        //     color: Colors.black87,
        //   ),
        // ),
        Tooltip(
          message: controller.isTodayUpdated.value ? 'Đã cập nhật hôm nay, không thể sửa đổi' : 'Mở form cập nhật',
          child: ElevatedButton(
            onPressed: controller.isTodayUpdated.value
                ? null
                : () {
                    controller.toggleUpdateForm();
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: controller.isUpdateFormVisible.value ? Colors.white : const Color(0xFF8D2929),
              disabledBackgroundColor: Colors.grey[300],
              disabledForegroundColor: Colors.grey[500],
              side: controller.isUpdateFormVisible.value ? const BorderSide(color: Color(0xFF8D2929), width: 1) : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              controller.isUpdateFormVisible.value ? 'Hủy' : 'Cập nhật',
              style: TextStyle(
                color: controller.isUpdateFormVisible.value ? const Color(0xFF8D2929) : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateForm(BuildContext context) {
    const String firstFieldLabel = 'Số ghi đầu';
    const String lastFieldLabel = 'Số ghi cuối';
    const String firstFieldHint = '0';
    const String lastFieldHint = 'Nhập số ghi cuối';

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ngày cập nhật',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller.dateController,
              readOnly: true,
              decoration: InputDecoration(
                hintText: 'Chọn ngày (dd/MM/yyyy)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                suffixIcon: const Icon(
                  Icons.calendar_today,
                  color: Color(0xff8d2929),
                  size: 20,
                ),
              ),
              onTap: () async {
                final lastUpdateDate = controller.lastOperatingUpdateDate;
                final now = DateTime.now();
                final initialDate =
                    (lastUpdateDate != null && now.isAfter(lastUpdateDate)) ? now : (lastUpdateDate ?? now);

                final firstSelectableDate = lastUpdateDate != null
                    ? DateTime(
                        lastUpdateDate.year,
                        lastUpdateDate.month,
                        lastUpdateDate.day,
                      ).add(const Duration(days: 1))
                    : DateTime(2000);

                final DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: initialDate,
                  firstDate: firstSelectableDate,
                  lastDate: now,
                  selectableDayPredicate: (DateTime val) {
                    if (lastUpdateDate == null) return true;
                    final valDay = DateTime(val.year, val.month, val.day);
                    final lastUpdateDay = DateTime(
                      lastUpdateDate.year,
                      lastUpdateDate.month,
                      lastUpdateDate.day,
                    );
                    return valDay.isAfter(lastUpdateDay);
                  },
                );

                if (pickedDate != null) {
                  final pickedDateTimeWithCurrentTime = DateTime(
                    pickedDate.year,
                    pickedDate.month,
                    pickedDate.day,
                    now.hour,
                    now.minute,
                    now.second,
                  );

                  if (lastUpdateDate != null && pickedDateTimeWithCurrentTime.isBefore(lastUpdateDate)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      CustomSnackbar.showCustomSnackBar(
                        Get.context!,
                        'Ngày cập nhật không được phép trước ngày cập nhật cuối cùng',
                        SnackbarType.error,
                      ),
                    );
                  } else {
                    controller.updateSelectedDateWithCurrentTime(pickedDate);
                  }
                }
              },
            ),
            const SizedBox(height: 16),
            const Text(
              firstFieldLabel,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller.uptimeController,
              readOnly: true,
              decoration: InputDecoration(
                hintText: firstFieldHint,
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey, width: 1),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            const Text(
              lastFieldLabel,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: controller.lastUptimeController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: lastFieldHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  controller.handleUpdate();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8D2929),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  'Xác nhận',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
