import 'package:intercommerce/features/catalog/data/dtos/product_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'products_response_dto.g.dart';

@JsonSerializable(createToJson: false, checked: true)
class ProductsResponseDto {
  const ProductsResponseDto({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProductsResponseDtoFromJson(json);

  final List<ProductDto> products;
  final int total;
  final int skip;
  final int limit;
}
