/// Thông tin CPU
class CPUInfo {
  final String processor;
  final String hardware;
  final String features;
  final int coreCount;
  final int minFrequency;
  final int maxFrequency;
  final int currentFrequency;
  final String architecture;
  final String? error;

  CPUInfo({
    required this.processor,
    required this.hardware,
    required this.features,
    required this.coreCount,
    required this.minFrequency,
    required this.maxFrequency,
    required this.currentFrequency,
    required this.architecture,
    this.error,
  });

  factory CPUInfo.fromMap(Map<String, dynamic> map) {
    return CPUInfo(
      processor: map['processor'] ?? 'Unknown',
      hardware: map['hardware'] ?? 'Unknown',
      features: map['features'] ?? 'Unknown',
      coreCount: map['coreCount'] ?? 0,
      minFrequency: map['minFrequency'] ?? 0,
      maxFrequency: map['maxFrequency'] ?? 0,
      currentFrequency: map['currentFrequency'] ?? 0,
      architecture: map['architecture'] ?? 'Unknown',
      error: map['error'],
    );
  }

  factory CPUInfo.empty() => CPUInfo(
        processor: 'Unknown',
        hardware: 'Unknown',
        features: 'Unknown',
        coreCount: 0,
        minFrequency: 0,
        maxFrequency: 0,
        currentFrequency: 0,
        architecture: 'Unknown',
      );

  @override
  String toString() {
    return 'CPU: $hardware ($coreCount cores, ${maxFrequency}MHz)';
  }
}
