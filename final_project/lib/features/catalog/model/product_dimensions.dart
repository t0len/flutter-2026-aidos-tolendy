import '../../../core/api/json_field.dart';

class ProductDimensions {
  const ProductDimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  factory ProductDimensions.fromJson(Map<String, dynamic> json) =>
      ProductDimensions(
        width: readField<num>(json, 'width').toDouble(),
        height: readField<num>(json, 'height').toDouble(),
        depth: readField<num>(json, 'depth').toDouble(),
      );

  final double width;
  final double height;
  final double depth;

  double get volumeLitres => width * height * depth / 1000;

  String get label =>
      '${width.toStringAsFixed(1)} × ${height.toStringAsFixed(1)} × '
      '${depth.toStringAsFixed(1)} cm';

  Map<String, dynamic> toJson() => {
    'width': width,
    'height': height,
    'depth': depth,
  };
}
