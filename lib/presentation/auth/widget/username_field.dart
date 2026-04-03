import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/auth/decoration.dart';
import 'package:flutter/material.dart';

class UsernameField extends StatelessWidget {
  final TextEditingController controller;
  // 💡 THÊM BIẾN CHỈ ĐỌC (readOnly)
  final bool readOnly;

  const UsernameField({
    super.key,
    required this.controller,
    // Giá trị mặc định là false (có thể chỉnh sửa)
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    // 💡 SỬ DỤNG IgnorePointer KHI readOnly LÀ true
    return IgnorePointer(
      ignoring: readOnly, // Bỏ qua tất cả các sự kiện chạm khi readOnly
      child: TextFormField(
        controller: controller,
        // Đặt readOnly: true nếu biến readOnly là true để ngăn chỉnh sửa
        readOnly: readOnly,
        keyboardType: TextInputType.text,
        // Style luôn giữ nguyên (không bị làm mờ)
        style: TextStyles.bodyText,
        decoration: inputDecoration('Tên đăng nhập', 'Nhập tên đăng nhập', Icons.person_outline_rounded),
        textInputAction: TextInputAction.next,
        // Validator chỉ chạy khi KHÔNG ở chế độ chỉ đọc
        validator: readOnly
            ? null
            : (value) => (value == null || value.trim().isEmpty) ? "Tên đăng nhập không được để trống." : null,
      ),
    );
  }
}
