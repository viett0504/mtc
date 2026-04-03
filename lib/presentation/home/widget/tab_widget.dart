import 'package:flutter/material.dart';

class PagedGridMenu extends StatefulWidget {
  final List<Widget> items;

  const PagedGridMenu({
    super.key,
    required this.items,
  });

  @override
  State<PagedGridMenu> createState() => _PagedGridMenuState();
}

class _PagedGridMenuState extends State<PagedGridMenu> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  late int _crossAxisCount;
  late int _itemsPerPage;
  late int _pageCount;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    _crossAxisCount = isTablet ? 6 : 4;
    const int rowCount = 2;
    _itemsPerPage = _crossAxisCount * rowCount;
    _pageCount = (widget.items.length / _itemsPerPage).ceil();

    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Stack(
        children: [
          // GridView chiếm hết chiều rộng
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - ((_crossAxisCount - 1) * 8)) / _crossAxisCount;
              const itemHeight = 89.0;
              const gridHeight = (itemHeight * 2) + 12;

              return SizedBox(
                height: gridHeight,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pageCount,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, pageIndex) {
                    final start = pageIndex * _itemsPerPage;
                    final end = (start + _itemsPerPage).clamp(0, widget.items.length);
                    final pageItems = widget.items.sublist(start, end);

                    return GridView.builder(
                      padding: EdgeInsets.zero,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _crossAxisCount,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 6,
                        childAspectRatio: itemWidth / itemHeight,
                      ),
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: pageItems.length,
                      itemBuilder: (context, index) => pageItems[index],
                    );
                  },
                ),
              );
            },
          ),

          // Icon Previous (overlay bên trái)
          if (_currentPage > 0)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    //   boxShadow: [
                    //     BoxShadow(
                    //       color: Colors.black.withOpacity(0.1),
                    //       blurRadius: 8,
                    //       offset: const Offset(0, 2),
                    //     ),
                    //   ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    // padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      _controller.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                  ),
                ),
              ),
            ),

          // Icon Next (overlay bên phải)
          if (_currentPage < _pageCount - 1)
            Positioned(
              right: -10,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .1),
                    shape: BoxShape.circle,
                    //   boxShadow: [
                    //     BoxShadow(
                    //       color: Colors.black.withOpacity(0.1),
                    //       blurRadius: 8,
                    //       offset: const Offset(0, 2),
                    //     ),
                    //   ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 18),
                    // padding: const EdgeInsets.all(8),
                    // constraints: const BoxConstraints(),
                    onPressed: () {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
