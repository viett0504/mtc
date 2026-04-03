/// Thông tin pin
class BatteryInfo {
  final int level;
  final double temperature;
  final double voltage;
  final String status;
  final String health;
  final String technology;
  final String? error;

  BatteryInfo({
    required this.level,
    required this.temperature,
    required this.voltage,
    required this.status,
    required this.health,
    required this.technology,
    this.error,
  });

  factory BatteryInfo.fromMap(Map<String, dynamic> map) {
    return BatteryInfo(
      level: map['level'] ?? 0,
      temperature: (map['temperature'] ?? 0.0).toDouble(),
      voltage: (map['voltage'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'Unknown',
      health: map['health'] ?? 'Unknown',
      technology: map['technology'] ?? 'Unknown',
      error: map['error'],
    );
  }

  factory BatteryInfo.empty() => BatteryInfo(
        level: 0,
        temperature: 0.0,
        voltage: 0.0,
        status: 'Unknown',
        health: 'Unknown',
        technology: 'Unknown',
      );

  @override
  String toString() {
    return 'Battery: $level% ($status) - $temperature°C';
  }
}
