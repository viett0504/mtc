/// Thông tin RAM
class MemoryInfo {
  final int totalRAM;
  final String totalRAMGB;
  final int availableRAM;
  final String availableRAMGB;
  final int usedRAM;
  final String usedRAMGB;
  final int threshold;
  final bool isLowMemory;
  final int memoryClass;
  final int largeMemoryClass;

  MemoryInfo({
    required this.totalRAM,
    required this.totalRAMGB,
    required this.availableRAM,
    required this.availableRAMGB,
    required this.usedRAM,
    required this.usedRAMGB,
    required this.threshold,
    required this.isLowMemory,
    required this.memoryClass,
    required this.largeMemoryClass,
  });

  factory MemoryInfo.fromMap(Map<String, dynamic> map) {
    return MemoryInfo(
      totalRAM: map['totalRAM'] ?? 0,
      totalRAMGB: map['totalRAM_GB'] ?? '0.00',
      availableRAM: map['availableRAM'] ?? 0,
      availableRAMGB: map['availableRAM_GB'] ?? '0.00',
      usedRAM: map['usedRAM'] ?? 0,
      usedRAMGB: map['usedRAM_GB'] ?? '0.00',
      threshold: map['threshold'] ?? 0,
      isLowMemory: map['isLowMemory'] ?? false,
      memoryClass: map['memoryClass'] ?? 0,
      largeMemoryClass: map['largeMemoryClass'] ?? 0,
    );
  }

  factory MemoryInfo.empty() => MemoryInfo(
        totalRAM: 0,
        totalRAMGB: '0.00',
        availableRAM: 0,
        availableRAMGB: '0.00',
        usedRAM: 0,
        usedRAMGB: '0.00',
        threshold: 0,
        isLowMemory: false,
        memoryClass: 0,
        largeMemoryClass: 0,
      );

  double get usagePercentage {
    if (totalRAM == 0) return 0;
    return (usedRAM / totalRAM) * 100;
  }

  @override
  String toString() {
    return 'RAM: $totalRAMGB GB (Used: $usedRAMGB GB)';
  }
}
