import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/list_asset_detail/asset_detail_model.dart' as asset_detail;
import 'package:base_getx/presentation/asset_management/asset_detail/detail_pages/Widget/maintenance_item.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HistoryTab extends StatelessWidget {
  final asset_detail.AssetDetails? assetDetails;

  const HistoryTab({super.key, this.assetDetails});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Giờ hoạt động gần đây - luôn hiển thị
        _buildOperatingHistoryCard(),

        // Lịch sử bảo trì - luôn hiển thị
        const SizedBox(height: 16),
        _buildMaintenanceHistoryCard(),
      ],
    );
  }

  // Card Giờ hoạt động gần đây - luôn hiển thị
  Widget _buildOperatingHistoryCard() {
    final hasData = assetDetails?.operatingHistory?.isNotEmpty == true;

    return _buildCardContainer(
      title: 'Giờ hoạt động gần đây',
      actionButton: _buildActionButton(
        label: 'Cập nhật',
        onPressed: () {
          if (assetDetails?.id != null) {
            Get.toNamed(
              Routes.assetUptimeDetailPage,
              arguments: assetDetails!.id!,
            );
          } else {
            Get.snackbar('Lỗi', 'Không có ID tài sản để xem chi tiết');
          }
        },
      ),
      child: hasData
          ? Column(
              children: assetDetails!.operatingHistory!.map((history) {
                return _buildHistoryRow(
                  date: (history.date)!.formatVietnamTime(),
                  hours: '${history.hours ?? 0} giờ',
                );
              }).toList(),
            )
          : _buildEmptyState(
              icon: Icons.access_time_outlined,
              message: 'Chưa có lịch sử hoạt động',
            ),
    );
  }

  // Card Lịch sử bảo trì - luôn hiển thị
  Widget _buildMaintenanceHistoryCard() {
    final hasData = assetDetails?.maintenanceHistory?.isNotEmpty == true;

    return _buildCardContainer(
      title: 'Lịch sử bảo trì',
      actionButton: _buildActionButton(
        label: 'Tạo mới',
        onPressed: () {
          if (assetDetails != null) {
            Get.toNamed(
              Routes.addMaintenancePage,
              arguments: {
                'assetId': assetDetails!.id,
                'assetName': assetDetails!.name,
                'assetCode': assetDetails!.assetCode,
              },
            );
          } else {
            Get.snackbar('Lỗi', 'Không có dữ liệu tài sản');
          }
        },
      ),
      child: hasData
          ? Column(
              children: assetDetails!.maintenanceHistory!
                  .map(
                    (maintenance) => MaintenanceItem(
                      label: maintenance.name ?? '---',
                      note: maintenance.maintenanceType ?? '---',
                      status: maintenance.stage ?? '---',
                      date: maintenance.requestDate ?? '---',
                    ),
                  )
                  .toList(),
            )
          : _buildEmptyState(
              icon: Icons.build_outlined,
              message: 'Chưa có lịch sử bảo trì',
            ),
    );
  }

  // Widget empty state cho từng card
  Widget _buildEmptyState({
    required IconData icon,
    required String message,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  // Widget container chung cho các card
  Widget _buildCardContainer({
    required String title,
    required Widget actionButton,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1.0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
              actionButton,
            ],
          ),
          const Divider(
            thickness: 1.0,
            color: Color(0xFFE7E7E8),
            height: 24,
          ),
          child,
        ],
      ),
    );
  }

  // Widget button hành động - đồng nhất và nhỏ gọn
  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFF8D2929), width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF8D2929),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Widget row hiển thị lịch sử hoạt động
  Widget _buildHistoryRow({
    required String date,
    required String hours,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            date,
            style: const TextStyle(fontSize: 14),
          ),
          Text(
            hours,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
