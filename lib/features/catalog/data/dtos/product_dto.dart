import 'package:json_annotation/json_annotation.dart';

part 'product_dto.g.dart';

@JsonSerializable(createToJson: false, checked: true)
class ProductDto {
  const ProductDto({
    required this.id,
    required this.title,
    required this.price,
    this.description = '',
    this.category = '',
    this.discountPercentage = 0,
    this.rating = 0,
    this.stock = 0,
    this.thumbnail = '',
    this.images = const [],
    this.brand,
  });

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);

  static const fields =
      'title,description,category,price,discountPercentage,rating,stock,thumbnail,images,brand';

  final int id;
  final String title;
  final String description;
  final String category;
  final num price;
  final num discountPercentage;
  final num rating;
  final int stock;
  final String thumbnail;
  final List<String> images;
  final String? brand;
}
