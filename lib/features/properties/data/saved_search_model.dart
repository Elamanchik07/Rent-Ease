class SavedSearch {
  final String id;
  final String name;
  final Map<String, dynamic> filters;
  final bool notify;
  final DateTime createdAt;

  SavedSearch({
    required this.id,
    required this.name,
    required this.filters,
    required this.notify,
    required this.createdAt,
  });

  factory SavedSearch.fromJson(Map<String, dynamic> json) {
    return SavedSearch(
      id: json['_id'],
      name: json['name'],
      filters: Map<String, dynamic>.from(json['filters']),
      notify: json['notify'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
