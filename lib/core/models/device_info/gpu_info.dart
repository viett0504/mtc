/// Thông tin GPU
class GPUInfo {
  final String vendor;
  final String renderer;
  final String version;
  final String glslVersion;
  final String extensions;
  final String? error;

  GPUInfo({
    required this.vendor,
    required this.renderer,
    required this.version,
    required this.glslVersion,
    required this.extensions,
    this.error,
  });

  factory GPUInfo.fromMap(Map<String, dynamic> map) {
    return GPUInfo(
      vendor: map['vendor'] ?? 'Unknown',
      renderer: map['renderer'] ?? 'Unknown',
      version: map['version'] ?? 'Unknown',
      glslVersion: map['glslVersion'] ?? 'Unknown',
      extensions: map['extensions'] ?? 'Unknown',
      error: map['error'],
    );
  }

  factory GPUInfo.empty() => GPUInfo(
        vendor: 'Unknown',
        renderer: 'Unknown',
        version: 'Unknown',
        glslVersion: 'Unknown',
        extensions: 'Unknown',
      );

  @override
  String toString() {
    return 'GPU: $renderer ($vendor)';
  }
}
