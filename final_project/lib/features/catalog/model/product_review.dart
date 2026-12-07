import '../../../core/api/json_field.dart';

class ProductReview {
  const ProductReview({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    required this.reviewerEmail,
    required this.date,
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) => ProductReview(
    rating: readField<num>(json, 'rating').toInt(),
    comment: readField<String>(json, 'comment'),
    reviewerName: readField<String>(json, 'reviewerName'),
    reviewerEmail: readField<String>(json, 'reviewerEmail'),
    date: readDate(json, 'date'),
  );

  final int rating;
  final String comment;
  final String reviewerName;
  final String reviewerEmail;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'rating': rating,
    'comment': comment,
    'reviewerName': reviewerName,
    'reviewerEmail': reviewerEmail,
    'date': date.toIso8601String(),
  };
}
