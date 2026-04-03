import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/common/utils/date_time_formatter.dart';
import 'package:base_getx/common/widget/common_date_range_picker_widget.dart';
import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/business/business_v2/business_model.dart';
import 'package:base_getx/presentation/business/controller.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class BusinessPage extends StatefulWidget {
  final bool isMyRequest;
  final bool isWorkFromHome;

  const BusinessPage({
    super.key,
    this.isMyRequest = true,
    this.isWorkFromHome = false,
  });

  @override
  State<BusinessPage> createState() => _BusinessPageState();
}

class _BusinessPageState extends State<BusinessPage> {
  late final BusinessController _controller;

  @override
  void initState() {
    _controller = BusinessController();
    if (Get.isRegistered<BusinessController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.setStartDate(DateTime.now().subtract(const Duration(days: 30)));
    _controller.setEndDate(DateTime.now().add(const Duration(days: 7)));
    _controller.getBusinessList(
      widget.isMyRequest,
      isRefresh: true,
      isWorkFromHome: widget.isWorkFromHome,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        widget.isWorkFromHome ? 'Đăng ký làm việc tại nhà' : 'Đăng ký công tác - đào tạo',
        actions: [
          IconButton(
            onPressed: () {
              Get.toNamed(
                Routes.createBusiness,
                arguments: {
                  'isMyRequest': widget.isMyRequest,
                  'isWorkFromHome': widget.isWorkFromHome,
                },
              )?.then((value) {
                if (value == true) {
                  _controller.getBusinessList(
                    widget.isMyRequest,
                    isRefresh: true,
                    isWorkFromHome: widget.isWorkFromHome,
                  );
                }
              });
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: AppColors.background,
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: 8,
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 48,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        /// Bộ chọn khoảng thời gian
                        Expanded(
                          child: CommonDateRangePicker(
                            initialStartDate: DateTime.now().subtract(const Duration(days: 30)),
                            initialEndDate: DateTime.now().add(const Duration(days: 7)),
                            onDateChanged: (start, end) {
                              _controller.setStartDate(start);
                              _controller.setEndDate(end);
                              _controller.getBusinessList(
                                widget.isMyRequest,
                                isWorkFromHome: widget.isWorkFromHome,
                                isRefresh: true,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),

                        /// Dropdown loại công tác (hoặc loại quản lý)
                        Expanded(
                          child: widget.isMyRequest ? _buildHeader(context) : _buildManagerHeader(context),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 12.0),
                    child: Divider(
                      height: 1,
                      color: AppColors.gray.withValues(alpha: 0.3),
                    ),
                  ),
                  _buildBusinessList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus(BusinessModel business) {
    Color background = switch (business.type) {
      BusinessType.confirm => const Color(0xFFFFE599),
      BusinessType.validate => const Color(0xFFB0E799),
      BusinessType.refuse => const Color(0xFFFEECEB),
      _ => const Color(0xFFFEECEB)
    };
    Color textColor = switch (business.type) {
      BusinessType.confirm => const Color(0xFFDEA500),
      BusinessType.validate => const Color(0xFF38761D),
      BusinessType.refuse => const Color(0xFFF04438),
      _ => const Color(0xFFF04438)
    };
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        business.type.title,
        style: TextStyles.title.copyWith(color: textColor, fontSize: 12),
      ),
    );
  }

  Widget _buildBusinessList() {
    return Expanded(
      child: Obx(
        () => SmartRefresher(
          controller: _controller.listController,
          header: const WaterDropHeader(
            complete: Text(''),
            completeDuration: Duration(milliseconds: 1),
          ),
          enablePullUp: true,
          onLoading: () => _controller.getBusinessList(
            widget.isMyRequest,
            isWorkFromHome: widget.isWorkFromHome,
          ),
          onRefresh: () => _controller.getBusinessList(
            widget.isMyRequest,
            isRefresh: true,
            isWorkFromHome: widget.isWorkFromHome,
          ),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _controller.businessList.length,
            itemBuilder: (context, index) {
              final item = _controller.businessList[index];
              return InkWell(
                onTap: () async {
                  final result = await Get.toNamed(
                    Routes.businessDetail,
                    arguments: {
                      "business": _controller.businessList[index],
                      "isMyRequest": widget.isMyRequest,
                      "isWorkFromHome": widget.isWorkFromHome,
                    },
                  );

                  if (result == true) {
                    _controller.getBusinessList(
                      widget.isMyRequest,
                      isRefresh: true,
                      isWorkFromHome: widget.isWorkFromHome,
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xffd2d2d2),
                        blurRadius: 0.5,
                        spreadRadius: 0.0,
                        offset: Offset(2.0, 2.0),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        Assets.images.icons.icCongtac.path,
                        width: 32,
                        height: 32,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.businessTripType?.name ?? '',
                              style: TextStyles.caption,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            widget.isMyRequest
                                ? Container()
                                : Text(
                                    item.employee?.name ?? '',
                                    style: TextStyles.caption2,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            Text(
                              DateFormatterUtil.formatFull(item.dateFrom.toString()) ?? '',
                              style: TextStyles.caption.copyWith(
                                fontSize: 12,
                                color: const Color(0xFF737373),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      _buildStatus(item),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0xffd2d2d2),
            blurRadius: 0.5,
            spreadRadius: 0.0,
            offset: Offset(2.0, 2.0),
          ),
        ],
      ),
      child: Obx(
        () => PopupMenuButton<BusinessType>(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          offset: const Offset(0, 48),
          itemBuilder: (BuildContext context) {
            return BusinessType.values.map((BusinessType status) {
              return PopupMenuItem<BusinessType>(
                value: status,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Padding đều cho tất cả items
                height: 48, // Chiều cao cố định cho thẳng hàng
                child: Row(
                  children: [
                    // Icon check với width cố định
                    SizedBox(
                      width: 24,
                      child: Obx(
                        () => _controller.typeList == status
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 20,
                              )
                            : const SizedBox(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Text với padding left cố định
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Text(
                          status.title,
                          style: TextStyles.caption.copyWith(
                            fontSize: 14, // Font size cố định
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList();
          },
          onSelected: (BusinessType selectedType) {
            _controller.setTypeList(selectedType);
            _controller.getBusinessList(
              widget.isMyRequest,
              isRefresh: true,
              isWorkFromHome: widget.isWorkFromHome,
            );
          },
          child: Container(
            height: 48, // Chiều cao cố định
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Text hiển thị giá trị hiện tại
                Expanded(
                  child: Text(
                    _controller.typeList.title,
                    style: TextStyles.caption.copyWith(
                      color: Colors.black,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                // Icon arrow down
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.grey[600],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildManagerHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0xffd2d2d2),
            blurRadius: 0.5,
            spreadRadius: 0.0,
            offset: Offset(2.0, 2.0),
          ),
        ],
      ),
      child: Obx(
        () => PopupMenuButton<BusinessManagerType>(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          offset: const Offset(0, 48),
          itemBuilder: (BuildContext context) {
            return BusinessManagerType.values.map((BusinessManagerType status) {
              return PopupMenuItem<BusinessManagerType>(
                value: status,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Padding đều cho tất cả items
                height: 48, // Chiều cao cố định cho thẳng hàng
                child: Row(
                  children: [
                    // Icon check với width cố định
                    SizedBox(
                      width: 24,
                      child: Obx(
                        () => _controller.typeManagerList == status
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 20,
                              )
                            : const SizedBox(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Text với padding left cố định
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Text(
                          status.title,
                          style: TextStyles.caption.copyWith(
                            fontSize: 14, // Font size cố định
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList();
          },
          onSelected: (BusinessManagerType selectedType) {
            _controller.setTypeManagerList(selectedType);
            _controller.getBusinessList(
              widget.isMyRequest,
              isRefresh: true,
              isWorkFromHome: widget.isWorkFromHome,
            );
          },
          child: Container(
            height: 48, // Chiều cao cố định
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Text hiển thị giá trị hiện tại
                Expanded(
                  child: Text(
                    _controller.typeManagerList.title,
                    style: TextStyles.caption.copyWith(
                      color: Colors.black,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                // Icon arrow down
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.grey[600],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
