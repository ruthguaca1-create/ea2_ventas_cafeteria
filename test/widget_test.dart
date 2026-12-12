import 'package:flutter_test/flutter_test.dart';
import 'package:ea2_ventas_cafeteria/models/producto.dart';
import 'package:ea2_ventas_cafeteria/models/venta.dart';

void main() {
  test('Producto convierte sus datos correctamente', () {
    final producto = Producto(
      id: 1,
      nombre: 'Café',
      categoria: 'Bebidas',
      precio: 2500,
      stock: 10,
      unidad: 'Unidad',
    );

    final datos = producto.toMap();
    final recuperado = Producto.fromMap(datos);

    expect(recuperado.nombre, 'Café');
    expect(recuperado.precio, 2500);
    expect(recuperado.stock, 10);
    expect(recuperado.activo, true);
  });

  test('Venta convierte sus datos correctamente', () {
    final venta = Venta(
      id: 1,
      productoId: 1,
      cantidad: 2,
      precioUnitario: 2500,
      total: 5000,
      metodoPago: 'Efectivo',
      fecha: '2026-12-12',
    );

    final datos = venta.toMap();
    final recuperada = Venta.fromMap(datos);

    expect(recuperada.productoId, 1);
    expect(recuperada.cantidad, 2);
    expect(recuperada.total, 5000);
    expect(recuperada.metodoPago, 'Efectivo');
  });
}
