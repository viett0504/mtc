class Job {
  final int id;
  final String? name;
  Job({required this.id, this.name});
  factory Job.fromJson(Map<String, dynamic> json) => Job(
    id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '') ?? 0,
    name: json['name']?.toString(),
  );
}