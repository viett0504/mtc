import 'package:base_getx/core/models/asset_lists/asset_condition.dart';
import 'package:flutter/material.dart';

class OwnerDropdown extends StatelessWidget {
  final String? selectedOwner;
  final Function(String?) onChanged;

  const OwnerDropdown({
    super.key,
    required this.selectedOwner,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(
          color: Color(0xFFEEEEEE),
          width: 1,
        ),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 8, bottom: 4),
              child: Text(
                'Đơn vị sở hữu',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF212121),
                ),
              ),
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedOwner,
                isExpanded: true,
                hint: const Text(
                  'Chọn đơn vị sở hữu',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF757575),
                ),
                items: ownerUnits.map((unit) {
                  return DropdownMenuItem<String>(
                    value: unit.id,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.business_rounded,
                          size: 20,
                          color: Color(0xFF757575),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            unit.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF212121),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
                selectedItemBuilder: (BuildContext context) {
                  return ownerUnits.map((unit) {
                    return Row(
                      children: [
                        const Icon(
                          Icons.business_rounded,
                          size: 20,
                          color: Color(0xFF757575),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            unit.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF212121),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
