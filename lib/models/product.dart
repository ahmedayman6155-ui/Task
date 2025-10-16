class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final List<dynamic> images; // fake store has single image; keep list for carousel

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.images,
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    return Product(
      id: j['id'],
      title: j['title'] ?? '',
      price: (j['price'] is int) ? (j['price'] as int).toDouble() : (j['price'] ?? 0.0),
      description: j['description'] ?? '',
      category: j['category'] ?? '',
      image: j['image'] ?? '',
      images: [j['image'] ?? ''],
    );
  }
}