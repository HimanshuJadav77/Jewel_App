class PolishColor {
  final int id;
  final String title; // Using 'title' for consistency with ProductType, map to 'name' for API

  PolishColor({
    required this.id,
    required this.title,
  });

  factory PolishColor.fromMap(Map<String, dynamic> map) {
    return PolishColor(
      id: map['id'] as int,
      title: map['title'] as String, // Assuming API returns 'title' for GET
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': title, // Map 'title' to 'name' for POST/PUT based on your API image
    };
  }

  PolishColor copyWith({
    int? id,
    String? title,
  }) {
    return PolishColor(
      id: id ?? this.id,
      title: title ?? this.title,
    );
  }

  @override
  String toString() {
    return 'PolishColor(id: $id, title: $title)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is PolishColor &&
        other.id == id &&
        other.title == title;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode;
  }
}
