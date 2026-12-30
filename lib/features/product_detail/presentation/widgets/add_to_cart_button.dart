import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddToCartButton extends StatefulWidget {
  const AddToCartButton({required this.onPressed, super.key});

  /// Devuelve `true` si el producto se agregó.
  final Future<bool> Function()? onPressed;

  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton> {
  static const _feedbackDuration = Duration(milliseconds: 1500);

  bool _added = false;
  Timer? _timer;

  Future<void> _handlePress() async {
    // Vibración táctil nativa + cambio visual para confirmar la acción.
    await HapticFeedback.mediumImpact();
    final added = await widget.onPressed?.call() ?? false;
    if (!added || !mounted) return;
    setState(() => _added = true);
    _timer?.cancel();
    _timer = Timer(_feedbackDuration, () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AnimatedScale(
      scale: _added ? 1.03 : 1,
      duration: const Duration(milliseconds: 150),
      child: FilledButton(
        onPressed: widget.onPressed == null ? null : _handlePress,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: _added ? colors.tertiary : null,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _added
              ? const Row(
                  key: ValueKey('added'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle),
                    SizedBox(width: 8),
                    Text('Agregado al carrito'),
                  ],
                )
              : const Row(
                  key: ValueKey('idle'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_shopping_cart),
                    SizedBox(width: 8),
                    Text('Agregar al carrito'),
                  ],
                ),
        ),
      ),
    );
  }
}
