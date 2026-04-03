class InventoryImage {
  final String name;
  final String datas;
  final String mimetype;

  InventoryImage({
    required this.name,
    required this.datas,
    required this.mimetype,
  });

  Map<String, dynamic> toJson() => {
        "name": name,
        "datas": datas,
        "mimetype": mimetype,
      };
}
