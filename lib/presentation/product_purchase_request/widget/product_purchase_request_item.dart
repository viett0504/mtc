import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/core/models/product_purchase_model/product_purchase_request_list_model.dart';
import 'package:base_getx/presentation/product_purchase_request/purchase_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class PurchaseRequestItem extends StatelessWidget {
  final PurchaseRequestModel item;
  final bool isMyRequest;

  const PurchaseRequestItem({
    super.key,
    required this.item,
    required this.isMyRequest,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(item.requestStatus);

    return InkWell(
      onTap: () {
        if (item.id != null) {
          Get.to(() => ProductPurchaseDetailPage(
            purchaseId: item.id!,
            isMyRequest: isMyRequest,
          ));
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(
              Assets.images.icons.icPurchase.path,
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? '---',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Các trường dữ liệu vẫn giữ nguyên vì tên không đổi
                  Text('Phòng ban: ${item.department?.name ?? '---'}'),
                  Text('Người tạo: ${item.requestOwner?.name ?? '---'}'),
                  Text('Ngày tạo: ${_formatDate(item.dateConfirmed)}'),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _mapStatus(item.requestStatus),
                style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Các hàm helper không thay đổi
  Color _getStatusColor(String? status) {
    switch (status) {
      case 'new':
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'refused':
      case 'cancel':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _mapStatus(String? status) {
    switch (status) {
      case 'new':
        return 'Mới';
      case 'approved':
        return 'Đã duyệt';
      case 'refused':
        return 'Từ chối';
      case 'pending':
        return 'Chờ duyệt';
      case 'cancel':
        return 'Đã huỷ';
      default:
        return 'Không xác định';
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '---';
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (e) {
      return '---';
    }
  }
}