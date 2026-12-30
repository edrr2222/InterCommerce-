import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intercommerce/app/router.dart';
import 'package:intercommerce/app/theme.dart';
import 'package:intercommerce/core/di/injection.dart';
import 'package:intercommerce/core/network/connectivity_cubit.dart';

class InterCommerceApp extends StatelessWidget {
  const InterCommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<ConnectivityCubit>();
        unawaited(cubit.start());
        return cubit;
      },
      child: MaterialApp.router(
        title: 'InterCommerce',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        routerConfig: appRouter,
      ),
    );
  }
}
