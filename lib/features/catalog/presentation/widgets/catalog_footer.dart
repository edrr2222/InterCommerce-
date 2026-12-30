import 'package:flutter/material.dart';
import 'package:intercommerce/features/catalog/presentation/cubit/catalog_state.dart';

class CatalogFooter extends StatelessWidget {
  const CatalogFooter({required this.state, required this.onRetry, super.key});

  final CatalogState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (state.isLoadingMore) {
      child = const CircularProgressIndicator();
    } else if (state.failure != null) {
      child = Column(
        children: [
          Text(state.failure!.message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      );
    } else if (!state.hasMore) {
      child = const Text('No hay más productos');
    } else {
      child = const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Center(child: child),
    );
  }
}
