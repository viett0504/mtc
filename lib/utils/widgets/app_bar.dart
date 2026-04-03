import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final PreferredSizeWidget? bottom;
  final void Function()? onPressedBack;
  final bool showSearchButton;
  final void Function(String)? onSearch;
  final String? searchHintText;
  final Widget? leading; // ✅ thêm dòng này

  const CustomAppBar(
    this.title, {
    super.key,
    this.actions,
    this.backgroundColor,
    this.borderRadius,
    this.bottom,
    this.onPressedBack,
    this.showSearchButton = false,
    this.onSearch,
    this.searchHintText,
    this.leading,
  });

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );
}

class _CustomAppBarState extends State<CustomAppBar> {
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    searchFocusNode.addListener(() {
      if (!searchFocusNode.hasFocus && isSearching) {
        setState(() {
          isSearching = false;
          searchController.clear();
          if (widget.onSearch != null) widget.onSearch!('');
        });
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: isSearching
          ? Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.red.shade300, width: 1),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchController,
                      focusNode: searchFocusNode,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: widget.searchHintText,
                        border: InputBorder.none,
                        hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                        prefixIcon: const Icon(Icons.search, color: Colors.black),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 12,
                        ),
                        suffixIcon: searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close, color: Colors.grey),
                                onPressed: () {
                                  searchController.clear();
                                  if (widget.onSearch != null) widget.onSearch!('');
                                  setState(() {});
                                },
                              )
                            : null,
                      ),
                      style: TextStyles.heading2.copyWith(fontSize: 14),
                      onChanged: (value) {
                        setState(() {});
                        if (widget.onSearch != null) widget.onSearch!(value);
                      },
                      onSubmitted: (value) {
                        setState(() {
                          isSearching = false;
                          searchFocusNode.unfocus();
                        });
                        if (widget.onSearch != null) widget.onSearch!(value);
                      },
                    ),
                  ),
                ),
              ],
            )
          : Text(
              widget.title,
              style: TextStyles.heading2.copyWith(fontSize: 18),
            ),
      flexibleSpace: Container(
        color: widget.backgroundColor,
        decoration: widget.backgroundColor != null
            ? null
            : BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.defaultGradient,
                ),
                borderRadius: widget.borderRadius ??
                    const BorderRadius.only(
                      bottomRight: Radius.circular(8),
                      bottomLeft: Radius.circular(8),
                    ),
              ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: widget.borderRadius ??
            const BorderRadius.only(
              bottomRight: Radius.circular(8),
              bottomLeft: Radius.circular(8),
            ),
      ),
      actions: isSearching
          ? null
          : [
              if (widget.showSearchButton)
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    setState(() {
                      isSearching = true;
                    });
                  },
                ),
              ...?widget.actions,
            ],
      leading: widget.leading ??
          Builder(
            builder: (context) => Get.key.currentState?.canPop() ?? false
                ? IconButton(
                    onPressed: widget.onPressedBack ?? () => Get.back(),
                    icon: const Icon(Icons.arrow_back_ios_rounded),
                  )
                : const SizedBox.shrink(),
          ),
      bottom: widget.bottom,
    );
  }
}
