import 'package:flutter/material.dart';

/// Elemento gráfico representativo da aplicação: ícone + nome "U-Fetch".
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'U-Fetch',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.28),
              gradient: LinearGradient(
                colors: [scheme.primary, scheme.tertiary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(Icons.bolt_rounded, color: scheme.onPrimary, size: size * 0.7),
          ),
          SizedBox(width: size * 0.3),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'U-', style: TextStyle(color: scheme.primary)),
                TextSpan(text: 'Fetch', style: TextStyle(color: scheme.onSurface)),
              ],
            ),
            style: TextStyle(fontSize: size * 0.75, fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
        ],
      ),
    );
  }
}
