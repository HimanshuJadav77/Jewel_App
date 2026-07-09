class StockCounter {
  final String id;
  final String name;

  StockCounter({
    required this.id,
    required this.name,
  });

  factory StockCounter.fromJson(Map<String, dynamic> json) {
    return StockCounter(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  StockCounter copyWith({
    String? id,
    String? name,
  }) {
    return StockCounter(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}
