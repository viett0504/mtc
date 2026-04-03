import 'package:base_getx/config/style/text_styles.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

class CommonTable extends StatefulWidget {
  final String title;
  final String column1Name;
  final String column2Name;
  final List<Map<String, dynamic>> data;

  const CommonTable({
    super.key,
    required this.title,
    required this.column1Name,
    required this.column2Name,
    required this.data,
  });

  @override
  State<CommonTable> createState() => _CommonTableState();
}

class _CommonTableState extends State<CommonTable> {
  int _sortColumnIndex = 1;
  bool _isAscending = true;
  late List<Map<String, dynamic>> sortedData;

  @override
  void initState() {
    super.initState();
    sortedData = List<Map<String, dynamic>>.from(widget.data);
  }

  @override
  void didUpdateWidget(CommonTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      sortedData = List<Map<String, dynamic>>.from(widget.data);
    }
  }

  double _getTableHeight(int rowCount) {
    const double headerHeight = 42;
    const double rowHeight = 42;
    return headerHeight + (rowCount * rowHeight);
  }

  void _sort<T>(Comparable<T> Function(Map<String, dynamic> d) getField, int columnIndex, bool ascending) {
    sortedData.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending ? Comparable.compare(aValue, bValue) : Comparable.compare(bValue, aValue);
    });
    setState(() {
      _sortColumnIndex = columnIndex;
      _isAscending = ascending;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double tableActualHeight = _getTableHeight(sortedData.length.clamp(1, 10));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: TextStyles.caption2),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[300]!, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: tableActualHeight,
              child: DataTable2(
                headingRowHeight: 43,
                dataRowHeight: 43,
                dataRowColor: MaterialStateProperty.all(Colors.white),
                columnSpacing: 0,
                horizontalMargin: 16,
                dividerThickness: 1,
                headingRowDecoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                  ),
                ),
                border: TableBorder(
                  horizontalInside: BorderSide(color: Colors.grey[300]!, width: 1.0),
                ),
                columns: [
                  DataColumn2(
                    label: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.column1Name,
                        style: TextStyles.caption2.copyWith(color: Colors.grey[700]),
                      ),
                    ),
                  ),
                  DataColumn2(
                    size: ColumnSize.M,
                    label: InkWell(
                      onTap: () => _sort<num>(
                            (d) => d['count'],
                        1,
                        _sortColumnIndex != 1 ? true : !_isAscending,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            widget.column2Name,
                            style: TextStyles.caption2.copyWith(color: Colors.grey[700]),
                          ),
                          const SizedBox(width: 4),
                          if (_sortColumnIndex == 1)
                            Icon(
                              _isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                              size: 16,
                              color: Colors.grey[700],
                            ),
                        ],
                      ),
                    ),
                    numeric: true,
                  ),
                ],
                rows: sortedData.map((item) {
                  return DataRow2(
                    cells: [
                      DataCell(
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item['name'],
                            style: TextStyles.caption2,
                            overflow: TextOverflow.visible,
                            maxLines: 2,
                          ),
                        ),
                      ),
                      DataCell(
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            item['count'].toString(),
                            style: TextStyles.caption2,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
