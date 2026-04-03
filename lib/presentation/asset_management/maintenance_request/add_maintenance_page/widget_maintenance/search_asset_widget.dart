import 'dart:async';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/models/search_asset/asset_model.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

// Model cho schedule item
class ScheduleData {
  final int id;
  final String name;
  
  ScheduleData({required this.id, required this.name});
}

class SearchAssetWidget extends StatefulWidget {
  final Function(AssetModel?, ScheduleData?) onAssetSelected;
  final AssetModel? selectedAsset;

  const SearchAssetWidget({
    super.key,
    required this.onAssetSelected,
    this.selectedAsset,
  });

  @override
  State<SearchAssetWidget> createState() => _SearchAssetWidgetState();
}

class _SearchAssetWidgetState extends State<SearchAssetWidget> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _results = []; // Lưu cả asset và schedule
  AssetModel? _selectedAsset;
  bool _isSearching = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _selectedAsset = widget.selectedAsset;
  }

  Future<void> _search(String keyword) async {
    if (keyword.isEmpty) return;
    setState(() => _isSearching = true);
    try {
      final body = {
        'page': 1,
        'page_size': 100,
        'keyword': keyword,
      };
      
      print('🔍 [SearchAssetWidget] Searching assets with keyword: $keyword');
      final response = await ApiService.call().searchAssetsMaintenanceV2(body);
      
      print('🔍 [SearchAssetWidget] Full API response: $response');

      final List<dynamic> jsonList = response['result']?['data'] ??
          response['maintenance_equipment_ids'] ??
          [];
      
      print('🔍 [SearchAssetWidget] API response data count: ${jsonList.length}');
      
      final results = <Map<String, dynamic>>[];
      for (var item in jsonList) {
        try {
          final asset = AssetModel.fromJson(item as Map<String, dynamic>);
          
          // Lấy schedule từ response (nếu có)
          ScheduleData? schedule;
          if (item['schedule'] != null && item['schedule'] is List) {
            final scheduleList = item['schedule'] as List;
            if (scheduleList.isNotEmpty) {
              final firstSchedule = scheduleList[0];
              schedule = ScheduleData(
                id: firstSchedule['id'] as int,
                name: firstSchedule['name'] as String,
              );
              print('🔍 [SearchAssetWidget] Asset ${asset.name} has schedule: ${schedule.name}');
            }
          }
          
          results.add({
            'asset': asset,
            'schedule': schedule,
          });
        } catch (e) {
          print('🔍 [SearchAssetWidget] Error parsing asset: $e, item: $item');
        }
      }
      
      print('🔍 [SearchAssetWidget] Parsed ${results.length} assets successfully');

      setState(() {
        _results.clear();
        _results.addAll(results);
        _isSearching = false;
      });
    } catch (e) {
      print('🔍 [SearchAssetWidget] Search error: $e');
      setState(() => _isSearching = false);
    }
  }

  void _onSearchChanged(String keyword) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _search(keyword);
    });
  }

  void _selectAsset(Map<String, dynamic> item) {
    final asset = item['asset'] as AssetModel;
    final schedule = item['schedule'] as ScheduleData?;
    
    setState(() {
      _selectedAsset = asset;
      _results.clear();
      _controller.clear();
    });
    
    print('🔍 [SearchAssetWidget] Selected asset: ${asset.name}, schedule: ${schedule?.name}');
    widget.onAssetSelected(_selectedAsset, schedule);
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
          if (_selectedAsset != null)
            Chip(
              label: Text(
                '${_selectedAsset!.name} (${_selectedAsset!.assetCode})',
              ),
              onDeleted: () {
                setState(() => _selectedAsset = null);
                widget.onAssetSelected(null, null);
              },
              backgroundColor: const Color(0xFFE7E7E7),
            ),
          const SizedBox(height: 8),
          _buildSearchBox(),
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
                  'Không tìm thấy tài sản',
                  style: TextStyles.caption,
                ),
              ),
            ),
          if (_results.isNotEmpty) _buildSearchResultList(),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return TextField(
      controller: _controller,
      onChanged: _onSearchChanged,
      textAlign: TextAlign.left,
      style: TextStyles.caption,
      decoration: InputDecoration(
        hintText: 'Tìm kiếm tài sản bảo trì',
        hintStyle: const TextStyle(color: AppColors.grayText),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_controller.text.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: _clearSearch,
              ),
            const Icon(Icons.search),
            // const SizedBox(width: 8),
          ],
        ),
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  Widget _buildSearchResultList() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: _results.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = _results[index];
          final asset = item['asset'] as AssetModel;
          final schedule = item['schedule'] as ScheduleData?;
          final isSelected = _selectedAsset?.id == asset.id;
          
          return ListTile(
            onTap: () => _selectAsset(item),
            title: Text(asset.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(asset.assetCode ?? ''),
              ],
            ),
            leading: Checkbox(
              value: isSelected,
              onChanged: (checked) => _selectAsset(item),
              activeColor: const Color(0xFFA13636),
            ),
          );
        },
      ),
    );
  }
}
