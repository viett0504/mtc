
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showDropdownBottomSheet({
  required String title,
  required List<String> options,
  required String selected,
  required Function(String) onSelected,
}) {
  showModalBottomSheet(
    context: Get.context!,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxSheetHeight =
                MediaQuery.of(context).size.height * 0.5;
            final itemHeight = 56.0;
            final totalHeight = (options.length * itemHeight) + 20;
            final shouldScroll = totalHeight > maxSheetHeight;

            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: maxSheetHeight,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold)),
                  ),
                  Flexible(
                    child: ListView.builder(
                      physics: shouldScroll
                          ? const BouncingScrollPhysics()
                          : const NeverScrollableScrollPhysics(),
                      itemCount: options.length,
                      itemBuilder: (_, index) {
                        final opt = options[index];
                        return ListTile(
                          title: Text(
                            opt,
                            style: TextStyle(
                              color:
                              opt == selected ? Colors.red : null,
                            ),
                          ),
                          onTap: () {
                            Get.back();
                            onSelected(opt);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
