class PostData<T> {
  final T? data;

  PostData({this.data});

  Map<String, dynamic> toJson(Map<String, dynamic> jsonT) => {
    "params": {
      "data": jsonT
    }
  };
}