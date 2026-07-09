class StoneColor {
  final int id;
  final String title; // Using 'title' for consistency, will map to 'name' for API

  StoneColor({
    required this.id,
    required this.title,
  });

  factory StoneColor.fromMap(Map<String, dynamic> map) {
    return StoneColor(
      id: map['id'] as int,
      title: map['title'] as String, // Assuming API returns 'title' for GET list
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': title, // Map 'title' to 'name' for POST/PUT based on your API image
    };
  }

  StoneColor copyWith({
    int? id,
    String? title,
  }) {
    return StoneColor(
      id: id ?? this.id,
      title: title ?? this.title,
    );
  }

  @override
  String toString() {
    return 'StoneColor(id: $id, title: $title)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is StoneColor &&
        other.id == id &&
        other.title == title;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode;
  }
}
