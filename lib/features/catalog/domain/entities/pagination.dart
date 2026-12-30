import 'package:freezed_annotation/freezed_annotation.dart';

part 'pagination.freezed.dart';

@freezed
abstract class Pagination with _$Pagination {
  const factory Pagination({
    required int loaded,
    required int total,
  }) = _Pagination;

  const Pagination._();

  bool get hasMore => loaded < total;
}
