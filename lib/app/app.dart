import 'package:flutter/material.dart';
import 'package:intercommerce/app/theme.dart';

class InterCommerceApp extends StatelessWidget {
  const InterCommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InterCommerce',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const Scaffold(
        body: Center(child: Text('InterCommerce')),
      ),
    );
  }
}
