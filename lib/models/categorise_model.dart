
/// A model class representing a Category.
///
/// This class is used to deserialize the JSON data received from the
/// category API endpoints.
class Category {
  final int? id;
  final String? title;
  final String? description;
  final String? image; // The image path or file name
  final String? imageUrl; // The full image URL
  final String? createdAt;
  final String? updatedAt;

  /// Creates a new [Category] instance.
  Category({
    this.id,
    this.title,
    this.description,
    this.image,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  /// Creates a [Category] instance from a JSON map.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      image: json['image'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  /// Converts this [Category] instance into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'image_url': imageUrl,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Creates a copy of this [Category] instance with optional new values.
  Category copyWith({
    int? id,
    String? title,
    String? description,
    String? image,
    String? imageUrl,
    String? createdAt,
    String? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Category(id: $id, title: $title, description: $description, image: $image, imageUrl: $imageUrl, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Category &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.image == image &&
        other.imageUrl == imageUrl &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    title.hashCode ^
    description.hashCode ^
    image.hashCode ^
    imageUrl.hashCode ^
    createdAt.hashCode ^
    updatedAt.hashCode;
  }
}
