import 'package:base_getx/common/utils/tiengviet/tiengviet.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/core/models/approver/approver_model.dart';
import 'package:base_getx/config/style/app_text.dart';

class ApproverDropdown extends StatelessWidget {
  final List<UserId> userOptions;
  final UserId? selectedUser;
  final ValueChanged<UserId> onChanged;

  const ApproverDropdown({
    super.key,
    required this.userOptions,
    required this.selectedUser,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showApproverPicker(context),
      child: InputDecorator(
        decoration: InputDecoration(
          hintText: AppStrings.selectApprove,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
        ),
        child: Text(
          selectedUser?.name ?? AppStrings.selectApprove,
          style: TextStyles.text14,
        ),
      ),
    );
  }

  void _showApproverPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return _ApproverPickerSheet(
          options: userOptions,
          selected: selectedUser,
          onSelected: onChanged,
        );
      },
    );
  }
}

class _ApproverPickerSheet extends StatefulWidget {
  final List<UserId> options;
  final UserId? selected;
  final ValueChanged<UserId> onSelected;

  const _ApproverPickerSheet({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<_ApproverPickerSheet> createState() => _ApproverPickerSheetState();
}

class _ApproverPickerSheetState extends State<_ApproverPickerSheet> {
  late List<UserId> filtered;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    filtered = widget.options;
    _controller.addListener(_filter);
  }

  void _filter() {
    final query = TiengViet.parse(_controller.text.toLowerCase());
    setState(() {
      filtered = widget.options.where((u) {
        final name = TiengViet.parse(u.name?.toLowerCase() ?? '');
        return name.contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min, // 👈 co chiều cao tối đa theo nội dung
            children: [
              // 🔍 Thanh tìm kiếm
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm người duyệt...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 📦 Danh sách kết quả - auto height, max = 400
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 400,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final user = filtered[index];
                    return ListTile(
                      title: Text(user.name ?? '---',style: TextStyles.bodyText,),
                      trailing: user.id == widget.selected?.id
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        widget.onSelected(user);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
