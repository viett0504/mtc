import 'package:base_getx/core/models/user/user.dart';
import 'package:base_getx/presentation/overtime/approve_select/approver_selector_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApproveSelectorWidget extends StatelessWidget {
  final ApproverSelectorController controller;
  final Rxn<User> selectedUser;
  final String label;

  const ApproveSelectorWidget({
    super.key,
    required this.controller,
    required this.selectedUser,
    this.label = 'Tìm kiếm người duyệt',
  });

  void _showSearchPopup(BuildContext context) {
    controller.searchController.clear();
    controller.searchResults.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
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
                      setStateSheet(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm người duyệt...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 400),
                    child: Obx(
                      () => ListView.separated(
                        shrinkWrap: true,
                        itemCount: controller.searchResults.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final user = controller.searchResults[index];
                          return ListTile(
                            title: Text('${user.name} (${user.code})'),
                            subtitle: Text(user.jobId?.name ?? ''),
                            trailing:
                                user.id == selectedUser.value?.id ? const Icon(Icons.check, color: Colors.green) : null,
                            onTap: () {
                              controller.selectUser(user);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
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
            child: Text(
              value ?? '',
              style: const TextStyle(color: Colors.black54),
            ),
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
        GestureDetector(
          onTap: () => _showSearchPopup(context),
          child: AbsorbPointer(
            child: Obx(
              () => TextFormField(
                controller: controller.searchController..text = selectedUser.value?.name ?? '',
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: label,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200, width: 2),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                readOnly: true,
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      selectedUser.value?.name == null ||
                      selectedUser.value!.name.isEmpty) {
                    return 'Vui lòng chọn người duyệt';
                  }
                  return null;
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => buildReadOnlyField(
            "Tên - Chức danh",
            '${selectedUser.value?.name ?? ''} - ${selectedUser.value?.jobId?.name ?? ''}',
          ),
        ),
        Obx(
          () => buildReadOnlyField(
            "Phòng/Ban/Bộ phận",
            selectedUser.value?.departmentId?.name,
          ),
        ),
      ],
    );
  }
}
