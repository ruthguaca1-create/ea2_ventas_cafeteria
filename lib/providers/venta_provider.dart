
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/venta.dart';
import 'producto_provider.dart';

class VentaProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _historialVentas = [];
  double _totalVendidoHoy = 0;

  List<Map<String, dynamic>> get historialVentas => _historialVentas;

  double get totalVendidoHoy => _totalVendidoHoy;

  Future<void> cargarHistorial() async {
    _historialVentas = await DatabaseHelper.obtenerHistorialVentas();

    final String fechaHoy =
        DateFormat('yyyy-MM-dd').format(DateTime.now());

    _totalVendidoHoy =
        await DatabaseHelper.totalVendidoEnFecha(fechaHoy);

    notifyListeners();
  }

  Future<void> registrarVenta(
    Venta venta,
    ProductoProvider productoProvider,
  ) async {
    await DatabaseHelper.registrarVenta(venta);

    await cargarHistorial();
    await productoProvider.cargarProductos();
  }
}
