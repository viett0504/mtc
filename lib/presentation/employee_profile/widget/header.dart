import 'dart:convert';

import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/employee_profile/controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

class HeaderAppbar extends StatefulWidget {
  final EmployeeProfileController controller;
  final int employeeId;

  const HeaderAppbar({super.key, required this.controller, required this.employeeId});

  @override
  State<HeaderAppbar> createState() => _HeaderAppbarState();
}

class _HeaderAppbarState extends State<HeaderAppbar> {
  @override
  void initState() {
    super.initState();
    if(widget.employeeId > 0) {
      widget.controller.getUserInfo(widget.employeeId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
       child: Builder(
          builder: (context) {
            final width = MediaQuery.sizeOf(context).width;
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: AppColors.defaultGradient,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Obx(() {
                final profile = widget.controller.user.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: ClipOval(
                            child: (profile?.image1920 != null && profile!.image1920!.isNotEmpty)
                                ? Image.memory(
                                    base64Decode(profile.image1920!),
                                    fit: BoxFit.fill,
                                    width: width / 4,
                                    height: width / 4,
                                    errorBuilder: (_, object, stackTrace) => _buildDefaultAvatar(width),
                                  )
                                : _buildDefaultAvatar(width),
                          ),
                        ),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile?.name ?? '',
                                style: TextStyles.heading2.copyWith(color: Colors.white),
                              ),
                              const SizedBox(
                                height: 6,
                              ),
                              Text(
                                "Mã nhân viên: ${profile?.code ?? ''}",
                                style: TextStyles.caption.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                profile?.jobName ?? '',
                                style: TextStyles.caption.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(
                                height: 3,
                              ),
                              Text(
                                'Email: ${profile?.workEmail}',
                                style: TextStyles.caption.copyWith(
                                  color: Colors.white,
                                ),
                              ),const SizedBox(
                                height: 3,
                              ),
                              Text(
                                'SĐT: ${profile?.mobilePhone}',
                                style: TextStyles.caption.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(
                                height: 3,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              ),
            );
          },
        )
    );
  }

  Widget _buildDefaultAvatar(double width) {
    return Container(
      color: Colors.white,
      width: width / 4,
      height: width / 4,
      child: Icon(Icons.person, size: width / 5),
    );
  }
}
