class BookModel {
  final int id;
  final String title;
  final String author;
  final String category;
  final double price;
  final String description;
  final String imageUrl;
  final int stock;
  final bool featured;
  final bool trending;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.stock,
    required this.featured,
    required this.trending,
  });

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      title: map['title']?.toString() ?? '',
      author: map['author']?.toString() ?? '',
      category: map['category']?.toString() ?? 'General',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      description: map['description']?.toString() ?? '',
      imageUrl: map['image_url']?.toString() ?? '',
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      featured: map['featured'] == true,
      trending: map['trending'] == true,
    );
  }
}