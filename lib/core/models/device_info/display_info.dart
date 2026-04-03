/// Thông tin màn hình
class DisplayInfo {
  final int widthPixels;
  final int heightPixels;
  final String resolution;
  final double density;
  final int densityDpi;
  final String densityName;
  final double xdpi;
  final double ydpi;
  final String screenSizeInches;
  final double scaledDensity;
  final double refreshRate;

  DisplayInfo({
    required this.widthPixels,
    required this.heightPixels,
    required this.resolution,
    required this.density,
    required this.densityDpi,
    required this.densityName,
    required this.xdpi,
    required this.ydpi,
    required this.screenSizeInches,
    required this.scaledDensity,
    required this.refreshRate,
  });

  factory DisplayInfo.fromMap(Map<String, dynamic> map) {
    return DisplayInfo(
      widthPixels: map['widthPixels'] ?? 0,
      heightPixels: map['heightPixels'] ?? 0,
      resolution: map['resolution'] ?? 'Unknown',
      density: (map['density'] ?? 0.0).toDouble(),
      densityDpi: map['densityDpi'] ?? 0,
      densityName: map['densityName'] ?? 'Unknown',
      xdpi: (map['xdpi'] ?? 0.0).toDouble(),
      ydpi: (map['ydpi'] ?? 0.0).toDouble(),
      screenSizeInches: map['screenSizeInches'] ?? '0.00',
      scaledDensity: (map['scaledDensity'] ?? 0.0).toDouble(),
      refreshRate: (map['refreshRate'] ?? 0.0).toDouble(),
    );
  }

  factory DisplayInfo.empty() => DisplayInfo(
        widthPixels: 0,
        heightPixels: 0,
        resolution: 'Unknown',
        density: 0.0,
        densityDpi: 0,
        densityName: 'Unknown',
        xdpi: 0.0,
        ydpi: 0.0,
        screenSizeInches: '0.00',
        scaledDensity: 0.0,
        refreshRate: 0.0,
      );

  @override
  String toString() {
    return 'Display: $resolution ($screenSizeInches") @ ${refreshRate}Hz';
  }
}
