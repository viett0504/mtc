import 'package:base_getx/core/models/inventory/asset_inventory_line.dart';
import 'package:flutter/material.dart';

class AssetInventoryLineCard extends StatefulWidget {
  final AssetInventoryLine line;
  final Function(String newState)? onUpdate;
  final VoidCallback? onCancel;
  final bool isFocused;
  final VoidCallback? onFocusRequest;
  final VoidCallback? onFocusLost;

  const AssetInventoryLineCard({
    super.key,
    required this.line,
    this.onUpdate,
    this.onCancel,
    this.isFocused = false,
    this.onFocusRequest,
    this.onFocusLost,
  });

  @override
  State<AssetInventoryLineCard> createState() => _AssetInventoryLineCardState();
}

class _AssetInventoryLineCardState extends State<AssetInventoryLineCard> {
  late String selectedState;
  late String originalState;
  bool hasUnsavedChanges = false;

  // Tất cả các trạng thái có thể hiển thị
  final Map<String, String> allStateOptions = {
    'not_inventoried': 'Chưa kiểm kê',
    'in_use': 'Đang sử dụng',
    'lost': 'Thất thoát',
    'damaged': 'Hỏng',
    'excess': 'Thừa',
    'not_found': 'Chưa tìm thấy',
  };

  // Chỉ các trạng thái được phép chọn khi cập nhật
  final Map<String, String> editableStateOptions = {
    'not_inventoried': 'Chưa kiểm kê',
    'not_found': 'Chưa tìm thấy',
    'lost': 'Thất thoát',
  };
  @override
  void initState() {
    super.initState();
    selectedState = widget.line.state;
    originalState = widget.line.state;
  }

  @override
  void didUpdateWidget(AssetInventoryLineCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFocused && !widget.isFocused) {
      if (hasUnsavedChanges) {
        // Có thay đổi chưa lưu → cảnh báo
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showUnsavedChangesDialog();
        });
      } else {
        // Sync với state mới từ server
        setState(() {
          selectedState = widget.line.state;
          originalState = widget.line.state;
        });
      }
    }
  }

  void _showUnsavedChangesDialog() {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFFF9800),
                size: 24,
              ),
              SizedBox(width: 10),
              Text(
                'Thông báo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: const Text(
            'Trạng thái đã thay đổi nhưng chưa được lưu. Vui lòng nhấn "Cập nhật" để lưu thay đổi.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Color(0xFF616161),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  selectedState = originalState;
                  hasUnsavedChanges = false;
                });
              },
              child: const Text(
                'Đóng',
                style: TextStyle(
                  color: Color(0xFF757575),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _handleStateChange(String newState) {
    setState(() {
      selectedState = newState;
      hasUnsavedChanges = (selectedState != originalState);
    });
  }

  void _handleUpdate() {
    widget.onUpdate?.call(selectedState);
    setState(() {
      originalState = selectedState;
      hasUnsavedChanges = false;
    });
  }

  void _handleCancel() {
    setState(() {
      selectedState = originalState;
      hasUnsavedChanges = false;
    });
    widget.onCancel?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getStatusColors(selectedState);

    return GestureDetector(
      onTap: () {
        if (selectedState == 'excess') return;
        if (!widget.isFocused) {
          widget.onFocusRequest?.call();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: widget.isFocused
              ? [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: widget.isFocused ? const Color(0xFF2196F3) : const Color(0xFFE0E0E0),
              width: widget.isFocused ? 1.5 : 1,
            ),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Tên tài sản và Dropdown trạng thái
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.line.assetName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF212121),
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Mã: ${widget.line.assetCode}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _buildStatusDropdown(colors),
                  ],
                ),

                const SizedBox(height: 12),
                Container(
                  height: 1,
                  color: const Color(0xFFF5F5F5),
                ),
                const SizedBox(height: 12),

                // Thông tin chi tiết
                _buildInfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Nhân viên sử dụng',
                  value: widget.line.assetEmployeeId?.name ?? 'Chưa phân công',
                ),

                const SizedBox(height: 10),

                _buildInfoRow(
                  icon: Icons.business_outlined,
                  label: 'Phòng ban sử dụng',
                  value: widget.line.assetDonViSoHuuId.name,
                ),

                // Ghi chú nếu có
                if (widget.line.note != null && widget.line.note != false) ...[
                  const SizedBox(height: 10),
                  _buildInfoRow(
                    icon: Icons.note_alt_outlined,
                    label: 'Ghi chú',
                    value: widget.line.note.toString(),
                    isNote: true,
                  ),
                ],

                // Action buttons
                if (widget.isFocused) ...[
                  const SizedBox(height: 10),
                  Container(
                    height: 1,
                    color: const Color(0xFFF5F5F5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: _handleCancel,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF757575),
                          side: const BorderSide(
                            color: Color(0xFFBDBDBD),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          minimumSize: const Size(70, 32),
                        ),
                        child: const Text(
                          'Huỷ bỏ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _handleUpdate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53935),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          minimumSize: const Size(80, 32),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (hasUnsavedChanges)
                              Container(
                                width: 5,
                                height: 5,
                                margin: const EdgeInsets.only(right: 5),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            const Text(
                              'Cập nhật',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusDropdown((Color, Color) colors) {
    final isExcess = selectedState == 'excess';
    return PopupMenuButton<String>(
      initialValue: selectedState,
      onSelected: _handleStateChange,
      enabled: widget.isFocused && !isExcess,
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      itemBuilder: (BuildContext context) {
        // Chỉ hiển thị các trạng thái được phép chỉnh sửa
        return editableStateOptions.entries.map((entry) {
          final itemColors = _getStatusColors(entry.key);
          final isSelected = entry.key == selectedState;

          return PopupMenuItem<String>(
            value: entry.key,
            height: 44,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? itemColors.$1.withOpacity(0.3) : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: itemColors.$2,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? itemColors.$2 : const Color(0xFF212121),
                      ),
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: itemColors.$2,
                    ),
                ],
              ),
            ),
          );
        }).toList();
      },
      child: Container(
        constraints: const BoxConstraints(minWidth: 110),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: colors.$1,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: colors.$2.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              allStateOptions[selectedState] ?? selectedState,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colors.$2,
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              color: colors.$2,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isNote = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF757575),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF616161),
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF757575),
                  ),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(
                    color: const Color(0xFF212121),
                    fontWeight: FontWeight.w500,
                    fontStyle: isNote ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  (Color, Color) _getStatusColors(String state) {
    switch (state) {
      case 'not_inventoried':
        return (
          const Color(0xFFFFF3E0), // Cam nhạt
          const Color(0xFFEF6C00), // Cam đậm
        );
      case 'in_use':
        return (
          const Color(0xFFE8F5E9), // Xanh lá nhạt
          const Color(0xFF2E7D32), // Xanh lá đậm
        );
      case 'not_found':
        return (
          const Color(0xFFE3F2FD), // Xanh dương nhạt
          const Color(0xFF1976D2), // Xanh dương đậm
        );
      case 'lost':
        return (
          const Color(0xFFFFEBEE), // Đỏ nhạt
          const Color(0xFFC62828), // Đỏ đậm
        );
      case 'damaged':
        return (
          const Color(0xFFFFF9C4), // Vàng nhạt
          const Color(0xFFF57F17), // Vàng đậm
        );
      case 'excess':
        return (
          const Color(0xFFF3E5F5), // Tím nhạt
          const Color(0xFF7B1FA2), // Tím đậm
        );
      default:
        return (
          const Color(0xFFF5F5F5), // Xám nhạt
          const Color(0xFF616161), // Xám đậm
        );
    }
  }
}
