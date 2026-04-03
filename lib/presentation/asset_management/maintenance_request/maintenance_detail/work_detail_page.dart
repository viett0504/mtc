import 'dart:convert';
import 'dart:io';

import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_detail_model.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_detail/maintenance_detail_controller.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/widgets/chip.dart';
import 'package:base_getx/utils/widgets/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class WorkDetailPage extends StatefulWidget {
  final WorkId work;
  final String? maintenanceType;
  final String? assetName;
  final String? assetCode;
  final String? requestDate;
  final int? systemRegistryId;
  final int? maintenanceId;

  const WorkDetailPage({
    Key? key,
    required this.work,
    this.maintenanceType,
    this.assetName,
    this.assetCode,
    this.requestDate,
    this.systemRegistryId,
    this.maintenanceId,
  }) : super(key: key);

  @override
  State<WorkDetailPage> createState() => _WorkDetailPageState();
}

class _WorkDetailPageState extends State<WorkDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String? _selectedState;

  late TextEditingController _problemCtrl;
  late TextEditingController _causeCtrl;
  late TextEditingController _solutionCtrl;
  late TextEditingController _conclusionCtrl;
  late TextEditingController _notesCtrl;

  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  // ✅ LIST ảnh mới chọn (base64) + file để preview
  final List<String> _beforeBase64List = [];
  final List<String> _afterBase64List = [];
  final List<File> _beforeFiles = [];
  final List<File> _afterFiles = [];

  // ✅ clear flag (nếu user muốn xóa hết ảnh server)
  bool _clearBefore = false;
  bool _clearAfter = false;

  bool get _isEditable {
    final s = (_selectedState ?? '').toLowerCase().trim();
    return s == 'doing' || s == 'in_progress';
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    final w = widget.work;
    _selectedState = w.state;

    _problemCtrl = TextEditingController(text: _cleanDash(w.problem));
    _causeCtrl = TextEditingController(text: _cleanDash(w.cause));
    _solutionCtrl = TextEditingController(text: _cleanDash(w.solution));
    _conclusionCtrl = TextEditingController(text: _cleanDash(w.conclusion));
    _notesCtrl = TextEditingController(text: _cleanDash(w.notes));
  }

  String _cleanDash(String? v) {
    if (v == null || v == '--') return '';
    return v;
  }

  String _safeText(dynamic v) {
    if (v == null || v == false) return '';
    if (v is String) return v;
    if (v is List) {
      if (v.isEmpty) return '';
      return (v.last ?? '').toString();
    }
    if (v is Map) {
      if (v['datas'] != null) return v['datas'].toString();
      if (v['url'] != null) return v['url'].toString();
    }
    return v.toString();
  }

  List<String> _safeList(dynamic v) {
    if (v == null || v == false) return [];
    if (v is String) return v.isEmpty ? [] : [v];
    if (v is List) {
      return v.map((e) => _safeText(e)).where((s) => s.isNotEmpty && s != 'false' && s != 'null').toList();
    }
    return [];
  }

  String _normalizeBase64(dynamic b64) {
    var s = _safeText(b64).trim();
    if (s.isEmpty) return '';
    final idx = s.indexOf('base64,');
    if (idx >= 0) s = s.substring(idx + 'base64,'.length);
    s = s.replaceAll(RegExp(r'\s+'), '');
    return s;
  }

  bool _looksLikeUrl(String s) {
    final x = s.toLowerCase();
    return x.startsWith('http://') || x.startsWith('https://');
  }

  bool _looksLikeBase64Image(String s) =>
      s.startsWith('/9j/') || s.startsWith('iVBOR') || s.startsWith('UklGR');

  @override
  void dispose() {
    _tabController.dispose();
    _problemCtrl.dispose();
    _causeCtrl.dispose();
    _solutionCtrl.dispose();
    _conclusionCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isBefore) async {
    if (!_isEditable) return;

    final source = await Get.bottomSheet<ImageSource>(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Máy ảnh'),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Thư viện'),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 35, // ✅ giảm size
      maxWidth: 800,
      maxHeight: 800,
    );

    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final b64 = _normalizeBase64(base64Encode(bytes));

    setState(() {
      if (isBefore) {
        _beforeFiles.add(File(picked.path));
        _beforeBase64List.add(b64);
        _clearBefore = false; // đã add ảnh mới thì bỏ clear
      } else {
        _afterFiles.add(File(picked.path));
        _afterBase64List.add(b64);
        _clearAfter = false;
      }
    });
  }

  void _removeImageAt({required bool isBefore, required int index}) {
    setState(() {
      if (isBefore) {
        if (index >= 0 && index < _beforeFiles.length) _beforeFiles.removeAt(index);
        if (index >= 0 && index < _beforeBase64List.length) _beforeBase64List.removeAt(index);
      } else {
        if (index >= 0 && index < _afterFiles.length) _afterFiles.removeAt(index);
        if (index >= 0 && index < _afterBase64List.length) _afterBase64List.removeAt(index);
      }
    });
  }

  void _clearAll({required bool isBefore}) {
    setState(() {
      if (isBefore) {
        _beforeFiles.clear();
        _beforeBase64List.clear();
        _clearBefore = true; // ✅ báo clear server list
      } else {
        _afterFiles.clear();
        _afterBase64List.clear();
        _clearAfter = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.work;
    final typeChip = MaintenanceRequestChips.typeChip(widget.maintenanceType);
    final statusChip = MaintenanceRequestChips.statusChip(w.state);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: const CustomAppBar('Chi tiết công việc'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE9E9E9)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(w.name ?? '--', style: TextStyles.title),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            typeChip,
                            const Spacer(),
                            if (statusChip != null) statusChip,
                          ],
                        ),
                        const SizedBox(height: 12),
                        _infoRow('Tài sản:', widget.assetName ?? '--'),
                        _infoRow('Mã tài sản:', widget.assetCode ?? '--'),
                        _infoRow('Ngày yêu cầu:', widget.requestDate ?? '--'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  _sectionCard('Mô tả công việc', [
                    Text(
                      _cleanDash(w.description).isEmpty ? '--' : _cleanDash(w.description),
                      style: TextStyles.caption2,
                    ),
                  ]),
                  const SizedBox(height: 14),

                  _sectionCard('Người được phân công', [
                    Row(
                      children: [
                        Icon(Icons.person_outline, size: 18, color: Colors.grey[600]),
                        const SizedBox(width: 6),
                        Text(w.userId?.name ?? '--', style: TextStyles.caption2),
                      ],
                    ),
                  ]),
                  const SizedBox(height: 14),

                  _sectionCard('Trạng thái', [_buildStatusDropdown()]),
                  const SizedBox(height: 14),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE9E9E9)),
                    ),
                    child: Column(
                      children: [
                        TabBar(
                          controller: _tabController,
                          labelColor: const Color(0xFF8D2929),
                          unselectedLabelColor: const Color(0xFF111827),
                          indicatorColor: const Color(0xFF8D2929),
                          indicatorWeight: 2,
                          tabs: const [
                            Tab(text: 'Kết quả'),
                            Tab(text: 'Hình ảnh'),
                          ],
                        ),
                        SizedBox(
                          height: 420,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildKetQuaTab(),
                              _buildHinhAnhTab(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildKetQuaTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _inputField('Vấn đề', _problemCtrl, 'Nhập vấn đề'),
          const SizedBox(height: 10),
          _inputField('Nguyên nhân', _causeCtrl, 'Nhập nguyên nhân'),
          const SizedBox(height: 10),
          _inputField('Giải pháp', _solutionCtrl, 'Nhập giải pháp'),
          const SizedBox(height: 10),
          _inputField('Kết luận', _conclusionCtrl, 'Nhập kết luận'),
          const SizedBox(height: 10),
          _inputField('Ghi chú', _notesCtrl, 'Nhập ghi chú'),
        ],
      ),
    );
  }

  Widget _buildHinhAnhTab() {
    // server có thể trả list
    final beforeServer = _safeList(widget.work.imageBeforeMaintenance);
    final afterServer = _safeList(widget.work.imageAfterMaintenance);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _imageGrid(
            label: 'Trước khi bảo trì',
            isBefore: true,
            serverItems: beforeServer,
          ),
          const SizedBox(height: 14),
          _imageGrid(
            label: 'Sau khi bảo trì',
            isBefore: false,
            serverItems: afterServer,
          ),
        ],
      ),
    );
  }

  Widget _imageGrid({
    required String label,
    required bool isBefore,
    required List<String> serverItems,
  }) {
    final canEdit = _isEditable;

    final files = isBefore ? _beforeFiles : _afterFiles;
    final clearFlag = isBefore ? _clearBefore : _clearAfter;

    // nếu user bấm clear -> không show server
    final effectiveServer = clearFlag ? <String>[] : serverItems;

    final totalCount = effectiveServer.length + files.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: TextStyles.caption2.copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            if (canEdit) ...[
              TextButton(
                onPressed: () => _pickImage(isBefore),
                child: const Text('Thêm ảnh'),
              ),
              TextButton(
                onPressed: () => _clearAll(isBefore: isBefore),
                child: const Text('Gỡ tất cả', style: TextStyle(color: Colors.red)),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),

        if (totalCount == 0)
          _placeholderContent(canUpload: canEdit)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (_, idx) {
              // server first, then local files
              if (idx < effectiveServer.length) {
                final s = effectiveServer[idx];
                return _serverImageTile(s, canEdit: false); // server tile chỉ xem
              }

              final localIdx = idx - effectiveServer.length;
              return _localImageTile(
                file: files[localIdx],
                canEdit: canEdit,
                onRemove: () => _removeImageAt(isBefore: isBefore, index: localIdx),
              );
            },
          ),
      ],
    );
  }

  Widget _localImageTile({
    required File file,
    required bool canEdit,
    required VoidCallback onRemove,
  }) {
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(file, fit: BoxFit.cover),
          ),
        ),
        if (canEdit)
          Positioned(
            top: 6,
            right: 6,
            child: InkWell(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 16, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  Widget _serverImageTile(String s, {required bool canEdit}) {
    final text = _safeText(s).trim();
    Widget child = _placeholderContent(canUpload: canEdit);

    if (_looksLikeUrl(text)) {
      child = Image.network(text, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholderContent());
    } else {
      final b64 = _normalizeBase64(text);
      if (_looksLikeBase64Image(b64)) {
        try {
          child = Image.memory(base64Decode(b64), fit: BoxFit.cover);
        } catch (_) {}
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: child,
    );
  }

  Widget _placeholderContent({bool canUpload = false}) {
    return Container(
      height: 150,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_outlined, size: 32, color: const Color(0xFF9CA3AF)),
          const SizedBox(height: 6),
          Text(
            canUpload ? 'Vui lòng chọn ảnh dưới 25 MB' : 'Chưa có hình ảnh',
            style: TextStyles.caption2.copyWith(color: const Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, -2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _isLoading
                  ? null
                  : () async {
                final ok = await _showCancelDialog();
                if (ok == true) Get.back();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Hủy', style: TextStyle(color: Colors.red)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _isLoading ? null : _onSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8D2929),
                disabledBackgroundColor: Colors.grey,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : const Text('Lưu', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onSave() async {
    final workId = widget.work.id;
    if (workId == null) {
      Get.snackbar('Lỗi', 'ID công việc không hợp lệ');
      return;
    }

    final maintenanceId = widget.maintenanceId;
    if (maintenanceId == null) {
      Get.snackbar('Lỗi', 'Không tìm thấy ID yêu cầu bảo trì');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final tag = maintenanceId.toString();
      
      // Đảm bảo controller được đăng ký với tag
      if (!Get.isRegistered<MaintenanceDetailController>(tag: tag)) {
        Get.put(
          MaintenanceDetailController(maintenanceRequestId: maintenanceId),
          tag: tag,
        );
      }
      
      final MaintenanceDetailController controller = Get.find<MaintenanceDetailController>(tag: tag);

      List<String>? beforeToSend;
      List<String>? afterToSend;

      if (_clearBefore) {
        beforeToSend = <String>[];
      } else if (_beforeBase64List.isNotEmpty) {
        beforeToSend = _beforeBase64List;
      } else {
        beforeToSend = null;
      }

      if (_clearAfter) {
        afterToSend = <String>[];
      } else if (_afterBase64List.isNotEmpty) {
        afterToSend = _afterBase64List;
      } else {
        afterToSend = null;
      }

      await controller.updateMaintenanceWorkRequest(
        workItemId: workId,
        systemRegistryId: widget.systemRegistryId ?? 0,
        problem: _problemCtrl.text,
        cause: _causeCtrl.text,
        solution: _solutionCtrl.text,
        conclusion: _conclusionCtrl.text,
        notes: _notesCtrl.text,
        state: _selectedState,
        imageBeforeMaintenance: beforeToSend,
        imageAfterMaintenance: afterToSend,
      );

      Get.back(result: true);
    } catch (e) {
      Get.snackbar('Lỗi', e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildStatusDropdown() {
    final options = [
      {'val': 'draft', 'label': 'Mới'},
      {'val': 'doing', 'label': 'Đang thực hiện'},
      {'val': 'done', 'label': 'Hoàn thành'},
    ];

    final current = (_selectedState ?? '').toLowerCase();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBEBEB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<String>(
          value: options.any((e) => e['val'] == current) ? current : null,
          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF9CA3AF), size: 20),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: InputBorder.none,
          ),
          items: options.map((opt) {
            return DropdownMenuItem<String>(
              value: opt['val'],
              child: Text(opt['label']!, style: TextStyles.caption2),
            );
          }).toList(),
          onChanged: (newVal) => setState(() => _selectedState = newVal),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyles.caption2.copyWith(color: const Color(0xFF6B7280))),
          ),
          Expanded(flex: 3, child: Text(value, style: TextStyles.caption2)),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9E9E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyles.title),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _inputField(String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyles.caption2.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          enabled: _isEditable,
          style: TextStyles.caption2,
          decoration: InputDecoration(
            hintText: _isEditable ? hint : '--',
            hintStyle: TextStyles.caption2.copyWith(color: const Color(0xFFBDBDBD)),
            filled: true,
            fillColor: _isEditable ? Colors.white : const Color(0xFFF5F5F5),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
            ),
          ),
        ),
      ],
    );
  }

  Future<bool?> _showCancelDialog() {
    return Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 22),
              SvgPicture.asset(Assets.images.logoWarning.path, width: 40, height: 40),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(fontSize: 17, color: Colors.black),
                    children: [
                      TextSpan(text: 'Công việc được lưu bạn'),
                      TextSpan(text: '\ncó muốn'),
                      TextSpan(text: ' hủy ', style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(text: 'không ?'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24)),
                      onTap: () => Get.back(result: false),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text('Hủy', style: TextStyle(fontSize: 17, color: Color(0xFFBDBDBD))),
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 58, color: const Color(0xFFE0E0E0)),
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(bottomRight: Radius.circular(24)),
                      onTap: () => Get.back(result: true),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text('Quay lại', style: TextStyle(fontSize: 17, color: Color(0xFF8D4B3B))),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}