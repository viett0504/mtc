import 'package:base_getx/presentation/asset_management/asset_managerment_page/controllers/asset_management_controller.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:face_checkin_library/config/style/text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterAssetPage extends StatefulWidget {
  const FilterAssetPage({super.key});

  @override
  State<FilterAssetPage> createState() => _FilterAssetPageState();
}

class _FilterAssetPageState extends State<FilterAssetPage> {
  late final AssetManagementController controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AssetManagementController>()) {
      controller = Get.find<AssetManagementController>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: const CustomAppBar('Bộ lọc tài sản'),
      body: GetBuilder<AssetManagementController>(
        init: controller,
        builder: (ctrl) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Bộ lọc",
                            style: TextStyles.title,
                          ),
                          IconButton(
                            onPressed: () => Get.back(),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ).paddingSymmetric(horizontal: 16, vertical: 16),
                      Divider(
                        color: Colors.grey.withAlpha(50),
                        height: 0,
                      ),
                      const SizedBox(height: 24),

                      // Nhóm tài sản
                      _buildOptionFilter(
                        title: "Nhóm tài sản",
                        currentSelected: ctrl.assetsTypesSelected.name ?? "",
                        onPressed: () => _showAssetTypeBottomSheet(context, ctrl),
                      ),
                      const SizedBox(height: 16),

                      // Đơn vị sử dụng
                      _buildOptionFilter(
                        title: "Đơn vị sử dụng",
                        currentSelected: ctrl.assetOwnerSelected.name ?? "",
                        onPressed: () => _showOwnerUnitBottomSheet(context, ctrl),
                      ),
                      const SizedBox(height: 16),

                      // Vị trí
                      _buildOptionFilter(
                        title: "Vị trí",
                        currentSelected: ctrl.assetLocationSelected.name ?? "",
                        onPressed: () => _showLocationBottomSheet(context, ctrl),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(
                color: Colors.grey.withAlpha(50),
                height: 0,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: 171,
                    child: ElevatedButton(
                      onPressed: () {
                        ctrl.clearFilter();
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: const Color(0xFFA13636),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(
                            color: Color(0xFFA13636),
                          ),
                        ),
                      ),
                      child: const Text('Đặt lại'),
                    ),
                  ),
                  SizedBox(
                    width: 171,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back(result: true);
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0xFFA13636),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Áp dụng'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }

  /// Bottom sheet cho Nhóm tài sản
  void _showAssetTypeBottomSheet(BuildContext context, AssetManagementController ctrl) {
    // Tạo list tạm để search
    List tempList = List.from(ctrl.allTypeOfAssets);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: 500,
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    "Nhóm tài sản",
                    style: TextStyles.title,
                  ),
                  const SizedBox(height: 16),
                  Divider(
                    color: Colors.grey.withAlpha(50),
                    height: 0,
                  ),
                  InputTextField(
                    hintText: "Tìm kiếm nhóm tài sản",
                    onFieldSubmitted: (value) {
                      setModalState(() {
                        if (value.isEmpty) {
                          tempList = List.from(ctrl.allTypeOfAssets);
                        } else {
                          tempList = ctrl.allTypeOfAssets.where((element) {
                            if (element.name != null) {
                              return element.name!.toLowerCase().contains(value.toLowerCase());
                            }
                            return false;
                          }).toList();
                        }
                      });
                    },
                  ).paddingSymmetric(vertical: 8, horizontal: 4),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: tempList.length,
                      itemBuilder: (context, index) {
                        final item = tempList[index];
                        return GestureDetector(
                          onTap: () {
                            ctrl.assetsTypesSelected = item;
                            ctrl.update();
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              item.name ?? "--",
                              style: TextStyles.caption.copyWith(
                                color: ctrl.assetsTypesSelected.id == item.id ? const Color(0xFF8D2929) : Colors.black,
                              ),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (_, __) => Divider(
                        color: Colors.grey.withAlpha(50),
                        height: 0,
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.withAlpha(50),
                    height: 0,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Bottom sheet cho Đơn vị sử dụng
  void _showOwnerUnitBottomSheet(BuildContext context, AssetManagementController ctrl) {
    List tempList = List.from(ctrl.allOwnerUnits);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: 500,
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    "Đơn vị sử dụng",
                    style: TextStyles.title,
                  ),
                  const SizedBox(height: 16),
                  Divider(
                    color: Colors.grey.withAlpha(50),
                    height: 0,
                  ),
                  InputTextField(
                    hintText: "Tìm kiếm đơn vị sử dụng",
                    onFieldSubmitted: (value) {
                      setModalState(() {
                        if (value.isEmpty) {
                          tempList = List.from(ctrl.allOwnerUnits);
                        } else {
                          tempList = ctrl.allOwnerUnits.where((element) {
                            if (element.name != null) {
                              return element.name!.toLowerCase().contains(value.toLowerCase());
                            }
                            return false;
                          }).toList();
                        }
                      });
                    },
                  ).paddingSymmetric(vertical: 8, horizontal: 4),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: tempList.length,
                      itemBuilder: (context, index) {
                        final item = tempList[index];
                        return GestureDetector(
                          onTap: () {
                            ctrl.assetOwnerSelected = item;
                            ctrl.update();
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              item.name ?? "--",
                              style: TextStyles.caption.copyWith(
                                color: ctrl.assetOwnerSelected.id == item.id ? const Color(0xFF8D2929) : Colors.black,
                              ),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (_, __) => Divider(
                        color: Colors.grey.withAlpha(50),
                        height: 0,
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.withAlpha(50),
                    height: 0,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Bottom sheet cho Vị trí
  void _showLocationBottomSheet(BuildContext context, AssetManagementController ctrl) {
    List tempList = List.from(ctrl.allLocations);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: 500,
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    "Vị trí",
                    style: TextStyles.title,
                  ),
                  const SizedBox(height: 16),
                  Divider(
                    color: Colors.grey.withAlpha(50),
                    height: 0,
                  ),
                  InputTextField(
                    hintText: "Tìm kiếm vị trí",
                    onFieldSubmitted: (value) {
                      setModalState(() {
                        if (value.isEmpty) {
                          tempList = List.from(ctrl.allLocations);
                        } else {
                          tempList = ctrl.allLocations.where((element) {
                            if (element.name != null) {
                              return element.name!.toLowerCase().contains(value.toLowerCase());
                            }
                            return false;
                          }).toList();
                        }
                      });
                    },
                  ).paddingSymmetric(vertical: 8, horizontal: 4),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: tempList.length,
                      itemBuilder: (context, index) {
                        final item = tempList[index];
                        return GestureDetector(
                          onTap: () {
                            ctrl.assetLocationSelected = item;
                            ctrl.update();
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              item.name ?? "--",
                              style: TextStyles.caption.copyWith(
                                color:
                                    ctrl.assetLocationSelected.id == item.id ? const Color(0xFF8D2929) : Colors.black,
                              ),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (_, __) => Divider(
                        color: Colors.grey.withAlpha(50),
                        height: 0,
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.withAlpha(50),
                    height: 0,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOptionFilter({
    required String title,
    required String currentSelected,
    VoidCallback? onPressed,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyles.caption2.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Text(
                  currentSelected,
                  style: TextStyles.caption2.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.keyboard_arrow_down_outlined,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    ).paddingSymmetric(horizontal: 16);
  }
}
