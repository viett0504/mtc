import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/presentation/in_out/hour_edit/widget/approver_selector_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApproveSelectorPage extends StatefulWidget {
  final void Function(User)? onUserSelected;

  const ApproveSelectorPage({super.key, this.onUserSelected});

  @override
  State<ApproveSelectorPage> createState() => _ApproveSelectorPageState();
}

class _ApproveSelectorPageState extends State<ApproveSelectorPage> {
  late ApproverSelectorController controller;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<ApproverSelectorController>()) {
      Get.put(
          ApproverSelectorController(onUserSelected: widget.onUserSelected));
    }
    controller = Get.find<ApproverSelectorController>();
  }

  void _showSearchPopup(BuildContext context) {
    controller.searchController.clear();
    controller.searchResults.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return StatefulBuilder(builder: (context, setStateSheet) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              top: 16,
              left: 16,
              right: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  autofocus: true,
                  controller: controller.searchController,
                  onChanged: (value) {
                    controller.onSearchChanged(value);
                    setStateSheet(() {}); // cập nhật bottom sheet
                  },
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm người duyệt...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: Obx(() => ListView.separated(
                        shrinkWrap: true,
                        itemCount: controller.searchResults.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final user = controller.searchResults[index];
                          return ListTile(
                            title: Text('${user.name} (${user.code})'),
                            subtitle: Text(user.jobId?.name ?? ''),
                            trailing: user.id ==
                                    controller.selectedUser.value?.id
                                ? const Icon(Icons.check, color: Colors.green)
                                : null,
                            onTap: () {
                              controller.selectUser(user);
                              Navigator.pop(context);
                              widget.onUserSelected?.call(user);
                            },
                          );
                        },
                      )),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  Widget buildReadOnlyField(String label, String? value) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(value ?? '',
                style: const TextStyle(color: Colors.black54)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Giao diện ô tìm kiếm (readonly, bấm để mở popup)
        GestureDetector(
          onTap: () => _showSearchPopup(context),
          child: AbsorbPointer(
            child: TextField(
              controller: controller.searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Tìm kiếm CBLĐ",
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        Obx(() => buildReadOnlyField(
              "Tên - Chức danh",
              '${controller.selectedUser.value?.name ?? ''} - ${controller.selectedUser.value?.jobId?.name ?? ''}',
            )),
        Obx(() => buildReadOnlyField(
              "Phòng/Ban/Bộ phận",
              controller.selectedUser.value?.departmentId?.name,
            )),
      ],
    );
  }
}
