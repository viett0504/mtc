import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/presentation/payment_request/list_request/list_request_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

// AppBar đơn giản, không có search
class ManySearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final PreferredSizeWidget? bottom;
  final void Function()? onPressedBack;
  final Widget? leading;

  const ManySearchAppBar(
    this.title, {
    super.key,
    this.actions,
    this.backgroundColor,
    this.borderRadius,
    this.bottom,
    this.onPressedBack,
    this.leading,
  });

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: Text(title, style: const TextStyle(fontSize: 18)),
      flexibleSpace: Container(
        color: backgroundColor,
        decoration: backgroundColor != null
            ? null
            : BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.defaultGradient,
                ),
                borderRadius: borderRadius ??
                    const BorderRadius.only(
                      bottomRight: Radius.circular(8),
                      bottomLeft: Radius.circular(8),
                    ),
              ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ??
            const BorderRadius.only(
              bottomRight: Radius.circular(8),
              bottomLeft: Radius.circular(8),
            ),
      ),
      actions: actions,
      leading: leading ??
          Builder(
            builder: (context) => Get.key.currentState?.canPop() ?? false
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded),
                    onPressed: () {
                      PaymentRequestController.call.resetAllFiltersInController();
                      if (onPressedBack != null) {
                        onPressedBack!();
                      } else {
                        Get.back();
                      }
                    },
                  )
                : const SizedBox.shrink(),
          ),
      bottom: bottom,
    );
  }
}

// Widget tìm kiếm - UI/UX cải thiện, gọn gàng hơn
class ImprovedSearchWidget extends StatefulWidget {
  final void Function(String)? onSearch;
  final String? searchHintText;

  const ImprovedSearchWidget({
    super.key,
    this.onSearch,
    this.searchHintText,
  });

  @override
  State<ImprovedSearchWidget> createState() => _ImprovedSearchWidgetState();
}

class _ImprovedSearchWidgetState extends State<ImprovedSearchWidget> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  final List<Map<String, String>> selectedFilters = [];

  OverlayEntry? _overlayEntry;
  final GlobalKey _searchBoxKey = GlobalKey();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    searchFocusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchFocusNode.removeListener(_onFocusChange);
    _removeOverlay();
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {});
    if (searchFocusNode.hasFocus && searchController.text.isNotEmpty && _hasAvailableKeys()) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  bool _hasAvailableKeys() {
    return searchKeys.any((k) => !selectedFilters.any((f) => f['key'] == k.key));
  }

  String _buildSearchPayload() {
    if (selectedFilters.isEmpty) {
      return searchController.text.trim();
    }
    return selectedFilters.map((m) {
      final v = (m['value'] ?? '').trim();
      return '${m['key']}:$v';
    }).join(', ');
  }

  void _onSelectSearchKey(SearchKey key) {
    final typed = searchController.text.trim();
    if (typed.isEmpty) return;

    setState(() {
      selectedFilters.add({
        'key': key.key,
        'label': key.label,
        'value': typed,
      });
    });

    searchController.clear();
    _removeOverlay();

    if (widget.onSearch != null) {
      widget.onSearch!(_buildSearchPayload());
    }

    if (_hasAvailableKeys()) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          FocusScope.of(context).requestFocus(searchFocusNode);
        }
      });
    } else {
      searchFocusNode.unfocus();
    }
  }

  void _removeFilter(int index) {
    setState(() {
      selectedFilters.removeAt(index);
    });

    if (widget.onSearch != null) {
      widget.onSearch!(_buildSearchPayload());
    }
  }

  void _clearAllFilters() {
    setState(() {
      selectedFilters.clear();
      searchController.clear();
    });

    _removeOverlay();
    searchFocusNode.unfocus();

    if (widget.onSearch != null) {
      widget.onSearch!('');
    }
  }

  void _showOverlay() {
    _removeOverlay();

    final renderBox = _searchBoxKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !mounted) return;

    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    final availableKeys = searchKeys.where((k) => !selectedFilters.any((f) => f['key'] == k.key)).toList();
    if (availableKeys.isEmpty) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _removeOverlay,
                child: Container(color: Colors.transparent),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: offset.dy + size.height + 4,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    shrinkWrap: true,
                    itemCount: availableKeys.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      thickness: 0.5,
                      color: Colors.grey[200],
                      indent: 12,
                      endIndent: 12,
                    ),
                    itemBuilder: (context, index) {
                      final k = availableKeys[index];
                      final typed = searchController.text;

                      return InkWell(
                        onTap: () => _onSelectSearchKey(k),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tìm theo ${k.label.replaceAll(':', '')}',
                                      style: TextStyles.text13.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    if (typed.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        typed,
                                        style: TextStyles.text12.copyWith(
                                          color: Colors.grey[500],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 12,
                                color: Colors.grey[400],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    final bool hasContent = searchController.text.isNotEmpty || selectedFilters.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search input - gọn gàng hơn
        Container(
          key: _searchBoxKey,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: searchFocusNode.hasFocus ? AppColors.primary : Colors.grey.shade300,
              width: 1,
            ),
            boxShadow: searchFocusNode.hasFocus
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 8),
                child: Icon(
                  Icons.search,
                  color: searchFocusNode.hasFocus ? AppColors.primary : Colors.grey[500],
                  size: 18,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: searchController,
                  focusNode: searchFocusNode,
                  style: TextStyles.text13.copyWith(
                    color: Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.searchHintText ?? 'Tìm kiếm...',
                    hintStyle: TextStyles.text13.copyWith(
                      color: Colors.grey[400],
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: (value) {
                    _debounce?.cancel();
                    _debounce = Timer(const Duration(milliseconds: 300), () {
                      if (value.isNotEmpty && _hasAvailableKeys() && searchFocusNode.hasFocus) {
                        _showOverlay();
                      } else {
                        _removeOverlay();
                      }
                    });
                    setState(() {});
                  },
                  onSubmitted: (value) {
                    final trimmed = value.trim();
                    if (trimmed.isEmpty) return;

                    if (selectedFilters.isEmpty) {
                      if (widget.onSearch != null) {
                        widget.onSearch!(trimmed);
                      }
                      _removeOverlay();
                      searchFocusNode.unfocus();
                    }
                  },
                ),
              ),
              if (hasContent)
                InkWell(
                  onTap: _clearAllFilters,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.close,
                      size: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              const SizedBox(width: 4),
            ],
          ),
        ),

        // Active filters - gọn gàng hơn
        if (selectedFilters.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: selectedFilters.asMap().entries.map((entry) {
              final index = entry.key;
              final filter = entry.value;
              final label = filter['label'] ?? '';
              final value = filter['value'] ?? '';

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.label_outline,
                      size: 12,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: label.replaceAll(':', ''),
                              style: TextStyles.text12.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(
                              text: ' ',
                            ),
                            TextSpan(
                              text: value,
                              style: TextStyles.text12.copyWith(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => _removeFilter(index),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.close,
                          size: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

class SearchKey {
  final String key;
  final String label;
  SearchKey({required this.key, required this.label});
}

List<SearchKey> searchKeys = [
  SearchKey(key: 'total_payment_proposed', label: 'Số tiền:'),
  SearchKey(key: 'partner_id.name', label: 'Đối tác:'),
  SearchKey(key: 'name', label: 'Số đề nghị:'),
];
