import 'dart:async';
import 'package:base_getx/core/models/search_user/search_user_model.dart';
import 'package:flutter/material.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';

class SearchUserWidget extends StatefulWidget {
  final int systemRegistryId;
  final Function(UserId?) onUserSelected;
  final UserId? selectedUser;

  const SearchUserWidget({
    super.key,
    required this.systemRegistryId,
    required this.onUserSelected,
    this.selectedUser,
  });

  @override
  State<SearchUserWidget> createState() => _SearchUserWidgetState();
}

class _SearchUserWidgetState extends State<SearchUserWidget> {
  final TextEditingController _controller = TextEditingController();
  final List<UserId> _results = [];
  UserId? _selectedUser;
  bool _isSearching = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _selectedUser = widget.selectedUser;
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
      final response = await ApiService.call().searchUserV2(body);

      final data = response['result']?['data'] ?? response['user_ids'] ?? [];

      List<UserId> results = [];
      if (data is List) {
        results = data.map((e) => UserId.fromJson(e)).toList();
      }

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

  void _selectUser(UserId user) {
    setState(() {
      _selectedUser = user;
      _results.clear();
      _controller.clear();
    });
    widget.onUserSelected(_selectedUser);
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
          if (_selectedUser != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE7E7E7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_selectedUser!.name} (${_selectedUser!.login})',
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedUser = null;
                        _results.clear();
                        _controller.clear();
                      });
                      widget.onUserSelected(null);
                    },
                    child: const Icon(Icons.close,
                        size: 18, color: Colors.black54),
                  ),
                ],
              ),
            ),
          if (_selectedUser == null)
            ...([
              const SizedBox(height: 8),
              _buildSearchBox(),
              if (_isSearching)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (!_isSearching &&
                  _controller.text.isNotEmpty &&
                  _results.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(
                    child: Text(
                      'Không tìm thấy người dùng',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                ),
              if (_results.isNotEmpty) _buildSearchResultList(),
            ]),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return TextField(
      controller: _controller,
      onChanged: _onSearchChanged,
      textAlign: TextAlign.left,
      decoration: InputDecoration(
        hintText: 'Tìm kiếm kỹ thuật viên',
        hintStyle: const TextStyle(
          color: Colors.grey,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_controller.text.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: _clearSearch,
              ),
            const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.search),
            ),
            const SizedBox(width: 8),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildSearchResultList() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: _results.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final user = _results[index];
          final isSelected = _selectedUser?.id == user.id;
          return ListTile(
            onTap: () => _selectUser(user),
            title: Text(user.name ?? ''),
            subtitle: Text(user.login ?? ''),
            leading: Checkbox(
              value: isSelected,
              onChanged: (checked) => _selectUser(user),
              activeColor: const Color(0xFFA13636),
            ),
          );
        },
      ),
    );
  }
}
