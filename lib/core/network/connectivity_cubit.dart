import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/network/network_info.dart';

@injectable
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._networkInfo) : super(true);

  final NetworkInfo _networkInfo;
  StreamSubscription<bool>? _subscription;

  Future<void> start() async {
    _subscription ??= _networkInfo.onStatusChange.listen(emit);
    final connected = await _networkInfo.isConnected;
    if (!isClosed) emit(connected);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
