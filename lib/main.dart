import 'package:flutter/material.dart';
import 'package:intercommerce/app/app.dart';
import 'package:intercommerce/core/di/injection.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Límite de la caché de imágenes en memoria (por defecto 100 MB / 1000).
  PaintingBinding.instance.imageCache
    ..maximumSize = 200
    ..maximumSizeBytes = 60 << 20;
  configureDependencies();
  runApp(const InterCommerceApp());
}
