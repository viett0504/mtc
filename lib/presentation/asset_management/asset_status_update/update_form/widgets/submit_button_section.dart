// submit_button_section.dart
import 'package:flutter/material.dart';
import 'package:base_getx/config/style/app_colors.dart';

class SubmitButtonSection extends StatelessWidget {
  final bool isSubmitting;
  final bool isValid;
  final VoidCallback onSubmit;

  const SubmitButtonSection({super.key, required this.isSubmitting, required this.isValid, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isValid && !isSubmitting ? onSubmit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isValid ? AppColors.primary : Colors.grey[300],
                    disabledBackgroundColor: isValid ? AppColors.primary : Colors.grey[300],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isSubmitting)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      else
                        Icon(Icons.check_circle_outline, color: isValid ? Colors.white : Colors.grey[500]),
                      const SizedBox(width: 8),
                      Text(
                        'Xác nhận cập nhật',
                        style: TextStyle(
                          color: isValid ? Colors.white : Colors.grey[500],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
