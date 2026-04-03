/// Thông tin bộ nhớ
class StorageInfo {
  final Map<String, dynamic> internal;
  final Map<String, dynamic> external;
  final bool isExternalStorageEmulated;
  final bool isExternalStorageRemovable;

  StorageInfo({
    required this.internal,
    required this.external,
    required this.isExternalStorageEmulated,
    required this.isExternalStorageRemovable,
  });

  factory StorageInfo.fromMap(Map<String, dynamic> map) {
    return StorageInfo(
      internal: Map<String, dynamic>.from(map['internal'] ?? {}),
      external: Map<String, dynamic>.from(map['external'] ?? {}),
      isExternalStorageEmulated: map['isExternalStorageEmulated'] ?? false,
      isExternalStorageRemovable: map['isExternalStorageRemovable'] ?? false,
    );
  }

  factory StorageInfo.empty() => StorageInfo(
        internal: {},
        external: {},
        isExternalStorageEmulated: false,
        isExternalStorageRemovable: false,
      );

  String get internalTotalGB => internal['totalStorage_GB'] ?? '0.00';
  String get internalAvailableGB => internal['availableStorage_GB'] ?? '0.00';
  String get internalUsedGB => internal['usedStorage_GB'] ?? '0.00';

  @override
  String toString() {
    return 'Internal: $internalTotalGB GB (Available: $internalAvailableGB GB)';
  }
}
