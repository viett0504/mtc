/// Thông tin hệ điều hành
class OSInfo {
  final String osName;
  final String osVersion;
  final int sdkVersion;
  final String securityPatch;
  final String buildId;
  final String incremental;
  final String codename;
  final String baseOS;

  OSInfo({
    required this.osName,
    required this.osVersion,
    required this.sdkVersion,
    required this.securityPatch,
    required this.buildId,
    required this.incremental,
    required this.codename,
    required this.baseOS,
  });

  factory OSInfo.fromMap(Map<String, dynamic> map) {
    return OSInfo(
      osName: map['osName'] ?? 'Unknown',
      osVersion: map['osVersion'] ?? 'Unknown',
      sdkVersion: map['sdkVersion'] ?? 0,
      securityPatch: map['securityPatch'] ?? 'Unknown',
      buildId: map['buildId'] ?? 'Unknown',
      incremental: map['incremental'] ?? 'Unknown',
      codename: map['codename'] ?? 'Unknown',
      baseOS: map['baseOS'] ?? 'Unknown',
    );
  }

  factory OSInfo.empty() => OSInfo(
        osName: 'Unknown',
        osVersion: 'Unknown',
        sdkVersion: 0,
        securityPatch: 'Unknown',
        buildId: 'Unknown',
        incremental: 'Unknown',
        codename: 'Unknown',
        baseOS: 'Unknown',
      );

  @override
  String toString() {
    return 'OS: $osName $osVersion (SDK $sdkVersion)';
  }
}
