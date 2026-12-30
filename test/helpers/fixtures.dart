import 'package:intercommerce/features/cart/domain/entities/cart_item.dart';
import 'package:intercommerce/features/catalog/data/dtos/product_dto.dart';
import 'package:intercommerce/features/catalog/data/dtos/products_response_dto.dart';
import 'package:intercommerce/features/catalog/domain/entities/product.dart';

Product buildProduct({
  int id = 1,
  String title = 'Producto',
  int price = 1000,
  String thumbnail = '',
}) => Product(
  id: id,
  title: title,
  description: 'Descripción',
  category: 'beauty',
  priceCents: price,
  discountPercentage: 10,
  rating: 4.5,
  stock: 5,
  thumbnail: thumbnail,
  images: const [],
  brand: 'Marca',
);

ProductDto buildProductDto({int id = 1, num price = 10}) => ProductDto(
  id: id,
  title: 'Producto $id',
  price: price,
);

ProductsResponseDto buildResponse(
  List<ProductDto> products, {
  int total = 30,
}) => ProductsResponseDto(
  products: products,
  total: total,
  skip: 0,
  limit: products.length,
);

CartItem buildCartItem({
  int productId = 1,
  int price = 1000,
  double discount = 0,
  int quantity = 1,
  int stock = 10,
}) => CartItem(
  productId: productId,
  title: 'Producto $productId',
  thumbnail: '',
  unitPriceCents: price,
  discountPercentage: discount,
  quantity: quantity,
  stock: stock,
);
