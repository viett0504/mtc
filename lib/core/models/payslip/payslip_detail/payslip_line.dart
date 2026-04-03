class PayslipLine {
  final int id;
  final String name;
  final double? total;

  PayslipLine({
    required this.id,
    required this.name,
    this.total,
  });

  factory PayslipLine.fromJson(Map<String, dynamic> json) {
    return PayslipLine(
      id: json['id'],
      name: json['name'],
      total: json['total'], // có thể null
    );
  }
}
