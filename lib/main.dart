import 'package:flutter/material.dart';
import 'package:intercommerce/app/app.dart';
import 'package:intercommerce/core/di/injection.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const InterCommerceApp());
}
