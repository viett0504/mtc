import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';

class SelectedField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String selectedValue;
  final List<String> options;
  final ValueChanged<String> onSelected;
  final String? placeholder;
  final bool isRequired;

  const SelectedField({
    super.key,
    required this.label,
    required this.selectedValue,
    required this.options,
    required this.onSelected,
    this.placeholder,
    this.isRequired = false, required this.icon,
  });

  _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              color: Colors.white,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 10),
                shrinkWrap: true,
                itemCount: options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (_, index) {
                  final option = options[index];
                  final isSelected = option == selectedValue;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFFEE2E2) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      title: Text(
                        option,
                        style: TextStyle(
                          color: isSelected ? const Color(0xFF8D2929) : Colors.black,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      onTap: () {
                        onSelected(option);
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: label,
                style: TextStyles.caption2.copyWith(color: Colors.black),
              ),
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: Colors.red,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () => _showBottomSheet(context),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                     selectedValue,
                    style: TextStyles.bodyText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                icon != null
                    ? Icon(icon, size: 18)
                    : const Icon(Icons.keyboard_arrow_down_outlined, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
