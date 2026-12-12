import 'package:flutter/material.dart';

class EtiquetaStock extends StatelessWidget {
  final int stock;

  const EtiquetaStock({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    String texto;
    Color color;

    if (stock == 0) {
      texto = 'Agotado';
      color = Colors.red;
    } else if (stock <= 5) {
      texto = 'Stock bajo';
      color = Colors.orange;
    } else {
      texto = 'Disponible';
      color = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}