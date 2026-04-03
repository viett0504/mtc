import 'dart:async';
import 'package:base_getx/core/models/work_management/partner_task_model.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class SearchPartnerWidget extends StatefulWidget {
  final ProjectTaskRequestModel? model;
  final Function(PartnerModel?) onPartnerSelected;
  final PartnerModel? selectedPartner;

  const SearchPartnerWidget({
    super.key,
    required this.model,
    required this.onPartnerSelected,
    this.selectedPartner,
  });

  @override
  State<SearchPartnerWidget> createState() => _SearchPartnerWidgetState();
}

class _SearchPartnerWidgetState extends State<SearchPartnerWidget> {
  final TextEditingController _controller = TextEditingController();
  final List<PartnerModel> _results = [];
  PartnerModel? _selectedPartner;
  bool _isSearching = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _selectedPartner = widget.selectedPartner;
  }

  Future<void> _search(String keyword) async {
    if (keyword.isEmpty) return;
    setState(() => _isSearching = true);
    try {
      final response = await ApiService.call().getPartner(
        keyword,
        widget.model?.systemRegistryId ?? 0,
      );
      final List<dynamic> jsonList = response['partner_ids'] ?? [];
      final results = jsonList.map((e) => PartnerModel.fromJson(e)).toList();

      setState(() {
        _results
          ..clear()
          ..addAll(results);
        _isSearching = false;
      });
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  void _onSearchChanged(String keyword) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _search(keyword);
    });
  }

  void _selectPartner(PartnerModel? partner) {
    setState(() {
      _selectedPartner = partner;
      _results.clear();
      _controller.clear();
    });
    widget.onPartnerSelected(partner);
  }

  void _clearSearch() {
    setState(() {
      _results.clear();
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).unfocus();
        _clearSearch();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSelectedPartner(),
          const SizedBox(height: 8),
          _searchBox(
            _controller,
            hint: 'Tìm khách hàng',
            onChanged: _onSearchChanged,
          ),
          if (_isSearching)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (!_isSearching && _controller.text.isNotEmpty && _results.isEmpty)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(
                child: Text(
                  'Không tìm thấy kết quả',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            ),
          if (_results.isNotEmpty) _buildSearchResultList(),
        ],
      ),
    );
  }

  Widget _buildSelectedPartner() {
    if (_selectedPartner == null) return const SizedBox();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        Chip(
          label: Text(_selectedPartner!.name),
          onDeleted: () => _selectPartner(null),
          deleteIcon: const Icon(Icons.close),
          backgroundColor: const Color(0xFFE7E7E7),
        ),
      ],
    );
  }

  Widget _buildSearchResultList() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: _results.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final partner = _results[index];
          final isSelected = _selectedPartner?.id == partner.id;
          return ListTile(
            onTap: () => _selectPartner(partner),
            title: Text(partner.name),
            leading: Checkbox(
              value: isSelected,
              onChanged: (checked) => _selectPartner(partner),
              activeColor: const Color(0xFFA13636),
            ),
          );
        },
      ),
    );
  }

  Widget _searchBox(
    TextEditingController controller, {
    String? hint,
    required ValueChanged<String> onChanged,
  }) =>
      TextField(
        controller: controller,
        onChanged: (val) => onChanged(val),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Color(0xFFA13636)),
                  onPressed: _clearSearch,
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF933636), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      );
}
