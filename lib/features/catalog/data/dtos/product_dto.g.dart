// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDto _$ProductDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'ProductDto',
  json,
  ($checkedConvert) {
    final val = ProductDto(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      title: $checkedConvert('title', (v) => v as String),
      price: $checkedConvert('price', (v) => v as num),
      description: $checkedConvert('description', (v) => v as String? ?? ''),
      category: $checkedConvert('category', (v) => v as String? ?? ''),
      discountPercentage: $checkedConvert(
        'discountPercentage',
        (v) => v as num? ?? 0,
      ),
      rating: $checkedConvert('rating', (v) => v as num? ?? 0),
      stock: $checkedConvert('stock', (v) => (v as num?)?.toInt() ?? 0),
      thumbnail: $checkedConvert('thumbnail', (v) => v as String? ?? ''),
      images: $checkedConvert(
        'images',
        (v) =>
            (v as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      ),
      brand: $checkedConvert('brand', (v) => v as String?),
    );
    return val;
  },
);
