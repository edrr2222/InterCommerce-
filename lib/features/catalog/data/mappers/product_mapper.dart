import 'package:drift/drift.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/features/catalog/data/dtos/product_dto.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

extension ProductDtoMapper on ProductDto {
  Product toEntity() => Product(
    id: id,
    title: title,
    description: description,
    category: category,
    priceCents: (price * 100).round(),
    discountPercentage: discountPercentage.toDouble(),
    rating: rating.toDouble(),
    stock: stock,
    thumbnail: thumbnail,
    images: images,
    brand: brand,
  );
}

extension ProductRowMapper on ProductRow {
  Product toEntity() => Product(
    id: id,
    title: title,
    description: description,
    category: category,
    priceCents: priceCents,
    discountPercentage: discountPercentage,
    rating: rating,
    stock: stock,
    thumbnail: thumbnail,
    images: images,
    brand: brand,
  );
}

extension ProductEntityMapper on Product {
  ProductsTableCompanion toCompanion({int? catalogPosition}) =>
      ProductsTableCompanion.insert(
        id: Value(id),
        title: title,
        description: description,
        category: category,
        priceCents: priceCents,
        discountPercentage: discountPercentage,
        rating: rating,
        stock: stock,
        thumbnail: thumbnail,
        images: images,
        brand: Value(brand),
        catalogPosition: catalogPosition == null
            ? const Value.absent()
            : Value(catalogPosition),
        updatedAt: DateTime.now(),
      );
}
