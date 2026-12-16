/// One product as fakestoreapi.com returns it.
///
/// `fromJson` is defensive on purpose: a missing or mistyped field becomes an
/// empty value instead of a crash in the middle of the grid.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
  });

  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;

  /// `men's clothing` reads better as `Men's clothing` on a card.
  String get displayCategory {
    if (category.isEmpty) {
      return category;
    }
    return category[0].toUpperCase() + category.substring(1);
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final Object? rawRating = json['rating'];
    final Object? rate = rawRating is Map<Object?, Object?>
        ? rawRating['rate']
        : null;
    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      imageUrl: json['image'] as String? ?? '',
      rating: (rate as num?)?.toDouble() ?? 0,
    );
  }

  /// Shape written to shared_preferences so the cached list can be restored
  /// without the network.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'price': price,
    'description': description,
    'category': category,
    'image': imageUrl,
    'rating': <String, dynamic>{'rate': rating},
  };
}
