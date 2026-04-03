String readAnyToString(Map<dynamic, dynamic> json, String key) {
  final data = json[key];
  if (data is String) {
    return data;
  } else if (data is bool) {
    return '';
  } else if (data is num) {
    return data.toString();
  } else {
    return '';
  }
}

int readAnyToInt(Map<dynamic, dynamic> json, String key) {
  final data = json[key];
  if (data is int) {
    return data;
  } else if (data is bool) {
    return 0;
  } else {
    return 0;
  }
}