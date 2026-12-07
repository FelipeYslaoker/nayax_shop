import 'dart:convert';

class Product {
  final int id;
  final String title;
  final double price;
  final String thumbnail;
  final List<String> images;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.thumbnail,
    required this.images,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int,
      title: map['title'] as String,
      price: (map['price'] as num).toDouble(),
      thumbnail: map['thumbnail'] as String,
      images: List<String>.from(map['images'] as List),
    );
  }

  factory Product.fromJson(String json) {
    return Product.fromMap(jsonDecode(json));
  }
}
