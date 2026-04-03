class LocationException implements Exception {
  final String message;
  final String? detailCode;
  LocationException(this.message, {this.detailCode});
  @override
  String toString() => message;
}
