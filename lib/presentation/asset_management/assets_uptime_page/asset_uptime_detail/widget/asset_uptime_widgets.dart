import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/core/models/Assets_time/asset_time_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/utils/widgets/custom_snackbar.dart'; // Add import for CustomSnackbar

class AssetList extends StatelessWidget {
  final List<Datum> assets;
  final Function(Datum)? onItemTap;

  const AssetList({super.key, required this.assets, this.onItemTap});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      itemCount: assets.length,
      itemBuilder: (context, index) {
        final asset = assets[index];
        return AssetCard(asset: asset);
      },
    );
  }
}

class AssetCard extends StatelessWidget {
  final Datum asset;

  const AssetCard({super.key, required this.asset});

  String formatVietnamTime(String? utcString) {
    if (utcString == null) return '--';
    try {
      DateTime utcTime = DateTime.parse(utcString).toUtc();
      DateTime vietnamTime = utcTime.add(const Duration(hours: 7));
      return '${vietnamTime.day.toString().padLeft(2, '0')}/'
          '${vietnamTime.month.toString().padLeft(2, '0')}/'
          '${vietnamTime.year} '
          '${vietnamTime.hour.toString().padLeft(2, '0')}:'
          '${vietnamTime.minute.toString().padLeft(2, '0')}:'
          '${vietnamTime.second.toString().padLeft(2, '0')}';
    } catch (e) {
      return '--';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String unit = (asset.operatingIndex?.uomUnit ?? 'giờ').trim();
    final String displayUnit = unit.isEmpty ? 'giờ' : unit;

    return GestureDetector(
      onTap: () {
        if (asset.id != null) {
          Get.toNamed(Routes.assetUptimeDetailPage, arguments: asset.id);
        } else {
          CustomSnackbar.showCustomSnackBar(
            Get.context!,
            'Không thể mở chi tiết. ID tài sản không hợp lệ.',
            SnackbarType.error,
          );
        }
      },
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: 370,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Assets.images.assetTime.image(
                      width: 32,
                      height: 32,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.broken_image,
                        size: 32,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            asset.name ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                            softWrap: true,
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xff8D2929),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              asset.donViSoHuuName ?? "",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Mã: ${asset.assetCode ?? '--'}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Cập nhật: ${formatVietnamTime(asset.lastOperatingUpdate)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${asset.totalOperatingHours ?? 0} $displayUnit (lũy kế)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
