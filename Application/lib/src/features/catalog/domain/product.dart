class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.colors,
    required this.sizes,
    required this.tags,
    required this.imageUrls,
    required this.descriptionSections,
    required this.shortDescription,
    required this.deliveryDays,
    required this.trending,
    required this.styleWith,
    required this.reviews,
  });

  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double originalPrice;
  final double rating;
  final int reviewCount;
  final List<String> colors;
  final List<String> sizes;
  final List<String> tags;
  final List<String> imageUrls;
  final Map<String, String> descriptionSections;
  final String shortDescription;
  final int deliveryDays;
  final bool trending;
  final List<String> styleWith;
  final List<ProductReview> reviews;

  double get discountPercentage =>
      ((originalPrice - price) / originalPrice * 100).roundToDouble();

  /// Safe access to the primary image URL with a placeholder fallback
  String get primaryImageUrl =>
      imageUrls.isNotEmpty ? imageUrls.first : 'https://placehold.co/400x500/F3ECE7/B0A09A?text=No+Image';

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      originalPrice: (json['originalPrice'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      colors: List<String>.from(json['colors'] as List<dynamic>),
      sizes: List<String>.from(json['sizes'] as List<dynamic>),
      tags: List<String>.from(json['tags'] as List<dynamic>),
      imageUrls: List<String>.from(json['imageUrls'] as List<dynamic>),
      descriptionSections: Map<String, String>.from(
        json['descriptionSections'] as Map<String, dynamic>,
      ),
      shortDescription: json['shortDescription'] as String,
      deliveryDays: json['deliveryDays'] as int,
      trending: json['trending'] as bool,
      styleWith: List<String>.from(json['styleWith'] as List<dynamic>),
      reviews: (json['reviews'] as List<dynamic>)
          .map(
            (review) => ProductReview.fromJson(
              Map<String, dynamic>.from(review as Map),
            ),
          )
          .toList(),
    );
  }
}

class ProductReview {
  const ProductReview({
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
  });

  final String author;
  final double rating;
  final String comment;
  final String date;

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      author: json['author'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      date: json['date'] as String,
    );
  }
}
