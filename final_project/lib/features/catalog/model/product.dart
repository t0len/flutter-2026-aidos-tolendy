import '../../../core/api/json_field.dart';
import 'product_dimensions.dart';
import 'product_review.dart';

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.dimensions,
    this.brand,
    this.reviews = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: readField<num>(json, 'id').toInt(),
    title: readField<String>(json, 'title'),
    description: readField<String>(json, 'description'),
    category: readField<String>(json, 'category'),
    price: readField<num>(json, 'price').toDouble(),
    rating: readField<num>(json, 'rating').toDouble(),
    stock: readField<num>(json, 'stock').toInt(),
    thumbnail: readField<String?>(json, 'thumbnail') ?? '',
    brand: readField<String?>(json, 'brand'),
    dimensions: ProductDimensions.fromJson(
      readObject(json['dimensions'], 'field "dimensions"'),
    ),
    reviews: [
      for (final r in readObjectList(
        json['reviews'] ?? const [],
        'field "reviews"',
      ))
        ProductReview.fromJson(r),
    ],
  );

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final int stock;
  final String thumbnail;
  final String? brand;
  final ProductDimensions dimensions;
  final List<ProductReview> reviews;

  bool get inStock => stock > 0;

  Product copyWith({String? title, double? price, int? stock}) => Product(
    id: id,
    title: title ?? this.title,
    description: description,
    category: category,
    price: price ?? this.price,
    rating: rating,
    stock: stock ?? this.stock,
    thumbnail: thumbnail,
    brand: brand,
    dimensions: dimensions,
    reviews: reviews,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    'rating': rating,
    'stock': stock,
    'thumbnail': thumbnail,
    'brand': brand,
    'dimensions': dimensions.toJson(),
    'reviews': [for (final r in reviews) r.toJson()],
  };
}
