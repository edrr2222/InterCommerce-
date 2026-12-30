import 'package:injectable/injectable.dart';
import 'package:intercommerce/features/cart/domain/repositories/cart_repository.dart';

@injectable
class ClearCart {
  const ClearCart(this._repository);

  final CartRepository _repository;

  Future<void> call() => _repository.clear();
}
