
class Venta {
  final int? id;
  final int productoId;
  final int cantidad;
  final double precioUnitario;
  final double total;
  final String metodoPago;
  final String fecha;

  Venta({
    this.id,
    required this.productoId,
    required this.cantidad,
    required this.precioUnitario,
    required this.total,
    required this.metodoPago,
    required this.fecha,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'producto_id': productoId,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'total': total,
      'metodo_pago': metodoPago,
      'fecha': fecha,
    };
  }

  factory Venta.fromMap(Map<String, dynamic> map) {
    return Venta(
      id: map['id'] as int?,
      productoId: map['producto_id'] as int,
      cantidad: map['cantidad'] as int,
      precioUnitario:
          (map['precio_unitario'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      metodoPago: map['metodo_pago'] as String,
      fecha: map['fecha'] as String,
    );
  }
}
