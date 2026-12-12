
import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';

class ProductoProvider extends ChangeNotifier {
  List<Producto> _productos = [];
  bool _cargando = false;

  List<Producto> get productos => _productos;
  bool get cargando => _cargando;

  int get totalActivos =>
      _productos.where((p) => p.activo).length;

  int get conStockBajo =>
      _productos.where((p) => p.activo && p.stock <= 5).length;

  Future<void> cargarProductos({String filtro = ''}) async {
    _cargando = true;
    notifyListeners();

    try {
      _productos = await DatabaseHelper.obtenerProductos(
        filtro: filtro,
      );
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> agregarProducto(Producto producto) async {
    await DatabaseHelper.insertarProducto(producto);
    await cargarProductos();
  }

  Future<void> actualizarProducto(Producto producto) async {
    await DatabaseHelper.actualizarProducto(producto);
    await cargarProductos();
  }

  Future<void> eliminarProducto(int id) async {
    final int ventasRegistradas =
        await DatabaseHelper.contarVentasProducto(id);

    if (ventasRegistradas > 0) {
      throw Exception(
        'El producto tiene ventas registradas y no se puede eliminar.',
      );
    }

    await DatabaseHelper.eliminarProducto(id);
    await cargarProductos();
  }

  Future<void> desactivarProducto(int id) async {
    await DatabaseHelper.desactivarProducto(id);
    await cargarProductos();
  }
}
