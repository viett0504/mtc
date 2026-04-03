/// Thông tin phần cứng
class HardwareInfo {
  final String manufacturer;
  final String brand;
  final String model;
  final String device;
  final String product;
  final String board;
  final String hardware;
  final String deviceId;
  final String fingerprint;
  final String serialNumber;
  final bool isPhysicalDevice;
  final List<String> supportedABIs;
  final List<String> supported32BitABIs;
  final List<String> supported64BitABIs;

  HardwareInfo({
    required this.manufacturer,
    required this.brand,
    required this.model,
    required this.device,
    required this.product,
    required this.board,
    required this.hardware,
    required this.deviceId,
    required this.fingerprint,
    required this.serialNumber,
    required this.isPhysicalDevice,
    required this.supportedABIs,
    required this.supported32BitABIs,
    required this.supported64BitABIs,
  });

  factory HardwareInfo.fromMap(Map<String, dynamic> map) {
    return HardwareInfo(
      manufacturer: map['manufacturer'] ?? 'Unknown',
      brand: map['brand'] ?? 'Unknown',
      model: map['model'] ?? 'Unknown',
      device: map['device'] ?? 'Unknown',
      product: map['product'] ?? 'Unknown',
      board: map['board'] ?? 'Unknown',
      hardware: map['hardware'] ?? 'Unknown',
      deviceId: map['deviceId'] ?? 'Unknown',
      fingerprint: map['fingerprint'] ?? 'Unknown',
      serialNumber: map['serialNumber'] ?? 'Unknown',
      isPhysicalDevice: map['isPhysicalDevice'] ?? false,
      supportedABIs: List<String>.from(map['supportedABIs'] ?? []),
      supported32BitABIs: List<String>.from(map['supported32BitABIs'] ?? []),
      supported64BitABIs: List<String>.from(map['supported64BitABIs'] ?? []),
    );
  }

  factory HardwareInfo.empty() => HardwareInfo(
        manufacturer: 'Unknown',
        brand: 'Unknown',
        model: 'Unknown',
        device: 'Unknown',
        product: 'Unknown',
        board: 'Unknown',
        hardware: 'Unknown',
        deviceId: 'Unknown',
        fingerprint: 'Unknown',
        serialNumber: 'Unknown',
        isPhysicalDevice: false,
        supportedABIs: [],
        supported32BitABIs: [],
        supported64BitABIs: [],
      );

  @override
  String toString() {
    return '$manufacturer $brand $model';
  }
}
