import 'package:flutter/material.dart';

class ButtonWidget extends StatelessWidget {
  final bool? isActive;
  final String? title;
  final VoidCallback? onPress;

  const ButtonWidget({super.key, this.isActive, this.title, this.onPress});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ?? false ? const Color(0xFFA13636) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFA13636)),
        ),
        child: Text(
          textAlign: TextAlign.center,
          title ?? 'Ok',
          style: TextStyle(
            color: isActive ?? false ? Colors.white : const Color(0xFFA13636),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
