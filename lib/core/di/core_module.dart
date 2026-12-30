import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:intercommerce/core/database/app_database.dart';
import 'package:intercommerce/core/network/dio_client.dart';
import 'package:intercommerce/core/network/network_info.dart';

@module
abstract class CoreModule {
  @lazySingleton
  Dio get dio => DioClient.create();

  @LazySingleton(dispose: closeDatabase)
  AppDatabase get database => AppDatabase();

  @lazySingleton
  Connectivity get connectivity => Connectivity();

  @lazySingleton
  NetworkInfo networkInfo(Connectivity connectivity) =>
      ConnectivityNetworkInfo(connectivity);
}

Future<void> closeDatabase(AppDatabase db) => db.close();
