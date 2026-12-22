class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.thumbnail,
    required this.image,
    this.rating,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final thumbnail = json['thumbnail'] as String;
    final images = json['images'] as List<dynamic>?;
    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      thumbnail: thumbnail,
      image: images == null || images.isEmpty
          ? thumbnail
          : images.first as String,
      rating: (json['rating'] as num?)?.toDouble(),
    );
  }

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final String thumbnail;
  final String image;
  final double? rating;

  String get priceLabel => '\$${price.toStringAsFixed(2)}';
}

String categoryLabel(String category) {
  final label = category.replaceAll('-', ' ');
  return label.isEmpty ? label : label[0].toUpperCase() + label.substring(1);
}
