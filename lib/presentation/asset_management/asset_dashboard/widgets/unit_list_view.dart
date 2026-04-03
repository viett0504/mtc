import 'package:base_getx/config/router/app_router.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_unit_model.dart';
import 'package:base_getx/core/models/asset_dashboard/dashboard_activity.dart';
import 'package:base_getx/core/models/asset_dashboard/maintenance_unit_model.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/card_item_history.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/card_item_maintenance.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/widgets/card_item_assets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

typedef UnitGroup = ({int id, String name, int? totalAsset, List<dynamic>? items});

class UnitListView extends StatefulWidget {
  final List<AssetUnitGroup>? assetGroups;
  final List<MaintenanceGroup>? maintenanceGroups;
  final List<AssetActivityGroup>? historyGroups;

  final int mode; // 1 = asset, 2 = maintenance, else → empty

  const UnitListView({
    super.key,
    this.assetGroups,
    this.maintenanceGroups,
    this.mode = 0,
    this.historyGroups,
  });

  @override
  State<UnitListView> createState() => _UnitListViewState();
}

class _UnitListViewState extends State<UnitListView> {
  final Map<int, bool> _expanded = {};
  int? _activeId;

  @override
  void initState() {
    super.initState();
    final groups = _getGroups();
    for (final group in groups) {
      _expanded[group.id] = false;
    }
  }

  List<UnitGroup> _getGroups() {
    if (widget.mode == 1) {
      return widget.assetGroups
              ?.map((g) => (id: g.id, name: g.name, totalAsset: g.totalAsset, items: g.items))
              .toList() ??
          [];
    }
    if (widget.mode == 2) {
      return widget.maintenanceGroups
              ?.map((g) => (id: g.id, name: g.name, totalAsset: g.totalAsset, items: g.items))
              .toList() ??
          [];
    }
    if (widget.mode == 3) {
      return widget.historyGroups
              ?.map((g) => (id: g.id, name: g.name, totalAsset: g.totalRequests, items: g.units))
              .toList() ??
          [];
    }
    return [];
  }

  LinearGradient _gradient(bool isActive, bool isEmpty) {
    if (isEmpty) {
      return const LinearGradient(
        colors: [Color(0xFFD2D2D2), Color(0xFFB3B2B2)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    }
    return LinearGradient(
      colors: isActive
          ? [const Color(0xFF5C6BC0), const Color(0xFF7986CB)]
          : [const Color(0xFFE8EAF6), const Color(0xFFD1C4E9)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = _getGroups();
    if (groups.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: groups.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final group = groups[index];
          final isExpanded = _expanded[group.id] ?? false;
          final isActive = _activeId == group.id;
          final isEmpty = group.totalAsset == 0;

          return Opacity(
            opacity: isEmpty ? 0.55 : 1.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildGroupHeader(
                  group: group,
                  isExpanded: isExpanded,
                  isActive: isActive,
                  isEmpty: isEmpty,
                  onToggle: () {
                    if (isEmpty) return;
                    setState(() {
                      _expanded[group.id] = !isExpanded;
                      _activeId = group.id;
                    });
                    Future.delayed(const Duration(milliseconds: 320), () {
                      if (mounted) setState(() => _activeId = null);
                    });
                  },
                ),
                if (!isEmpty)
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _buildItemGrid(group.items!, group.id),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGroupHeader({
    required UnitGroup group,
    required bool isExpanded,
    required bool isActive,
    required bool isEmpty,
    required VoidCallback onToggle,
  }) {
    return InkWell(
      onTap: isEmpty ? null : onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          gradient: _gradient(isActive, isEmpty),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isActive && !isEmpty
              ? [
                  BoxShadow(
                    color: const Color(0xFF5C6BC0).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : isEmpty
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            if (isEmpty) ...[
              Icon(Icons.inbox_outlined, color: Colors.grey[400], size: 20),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                group.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isEmpty ? FontWeight.w600 : FontWeight.w700,
                  color: isEmpty
                      ? Colors.grey[600]
                      : isActive
                          ? Colors.white
                          : const Color(0xFF1A1A1A),
                  letterSpacing: 0.15,
                ),
              ),
            ),
            _buildCountBadge(group.totalAsset!, isEmpty, isActive),
            if (!isEmpty) ...[
              const SizedBox(width: 8),
              Icon(
                isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                color: isActive ? Colors.white : const Color(0xFF5C6BC0),
                size: 24,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCountBadge(int count, bool isEmpty, bool isActive) {
    return Container(
      constraints: const BoxConstraints(minWidth: 44),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isEmpty
            ? Colors.grey[300]
            : isActive
                ? Colors.white.withOpacity(0.25)
                : const Color(0xFF5C6BC0).withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEmpty
              ? Colors.grey[400]!
              : isActive
                  ? Colors.white.withOpacity(0.9)
                  : const Color(0xFF5C6BC0).withOpacity(0.5),
          width: 1.4,
        ),
      ),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isEmpty
              ? Colors.grey[600]
              : isActive
                  ? Colors.white
                  : const Color(0xFF3949AB),
        ),
      ),
    );
  }

  Widget _buildItemGrid(List<dynamic> items, int groupId) {
    final aspectRatio = widget.mode == 1
        ? 1.40
        : widget.mode == 2
            ? 1.03
            : 1.05;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: aspectRatio,
      ),
      itemBuilder: (context, i) {
        final item = items[i];
        final color = AppColors.defaultColors[i % AppColors.defaultColors.length];

        if (widget.mode == 1) {
          return CardItemAssets(
            item: item as AssetUnit,
            itemColor: color,
            onTapItemUnit: (unit) => Get.toNamed(
              Routes.assetDashboardDetailPage,
              arguments: {'unitId': unit.id.toString()},
            ),
          );
        }

        if (widget.mode == 2) {
          return CardItemMaintenance(
            item: item,
            itemColor: color,
            onTapItemUnit: (_) {}, // thêm logic nếu cần
          );
        }

        if (widget.mode == 3) {
          return CardItemHistory(
            item: item,
            itemColor: color,
            onTapItemUnit: (_) {}, // thêm logic nếu cần
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
