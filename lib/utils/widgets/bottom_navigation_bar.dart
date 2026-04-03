import 'package:base_getx/presentation/work_management/view/button_widget.dart';
import 'package:flutter/material.dart';

class BottomNavigationWidget extends StatelessWidget {
  final Widget? child;
  final String? title;
  final bool? isActive;
  final Function()? onPress;

  const BottomNavigationWidget(
      {super.key, this.child, this.title, this.isActive, this.onPress});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            offset: Offset(0, -0.5), // bóng phía trên
            blurRadius: 4,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      child: child ??
          ButtonWidget(
            title: title ?? 'Thêm công việc',
            isActive: true,
            onPress: onPress ?? () async {},
          ),
    );
  }
}
