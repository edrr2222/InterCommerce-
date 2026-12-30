import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intercommerce/core/utils/result.dart';
import 'package:intercommerce/features/catalog/domain/usecases/search_products.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/search_cubit.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/search_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class _MockSearchProducts extends Mock implements SearchProducts {}

void main() {
  late _MockSearchProducts search;

  setUp(() {
    search = _MockSearchProducts();
    when(() => search(any())).thenAnswer((_) async => Ok([buildProduct()]));
  });

  test('espera a que el usuario deje de escribir antes de buscar', () {
    fakeAsync((async) {
      final cubit = SearchCubit(search)
        ..queryChanged('ip')
        ..queryChanged('iph')
        ..queryChanged('iphone');

      async.elapse(const Duration(milliseconds: 500));

      verify(() => search('iphone')).called(1);
      verifyNever(() => search('ip'));
      expect(cubit.state.status, SearchStatus.success);
      expect(cubit.state.results, hasLength(1));
    });
  });

  test('borrar el texto vuelve al estado inicial sin buscar', () {
    fakeAsync((async) {
      final cubit = SearchCubit(search)..queryChanged('   ');

      async.elapse(const Duration(seconds: 1));

      verifyNever(() => search(any()));
      expect(cubit.state, const SearchState());
    });
  });
}
