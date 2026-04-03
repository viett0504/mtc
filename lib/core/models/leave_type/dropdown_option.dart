class DropdownOption {
  final String title;
  final dynamic value;

  DropdownOption({required this.title, required this.value});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is DropdownOption &&
              runtimeType == other.runtimeType &&
              title == other.title &&
              value == other.value;

  @override
  int get hashCode => title.hashCode ^ value.hashCode;
}
