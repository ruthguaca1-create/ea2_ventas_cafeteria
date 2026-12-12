
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/venta_provider.dart';

class HistorialVentasPage extends StatefulWidget {
  const HistorialVentasPage({super.key});

  @override
  State<HistorialVentasPage> createState() => _HistorialVentasPageState();
}

class _HistorialVentasPageState extends State<HistorialVentasPage> {
  final NumberFormat _formatoMoneda =
      NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<VentaProvider>().cargarHistorial();
      }
    });
  }

  String _formatearFecha(String fecha) {
    try {
      final DateTime fechaConvertida = DateTime.parse(fecha);
      return DateFormat('dd/MM/yyyy hh:mm a').format(fechaConvertida);
    } catch (_) {
      return fecha;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ventas = context.watch<VentaProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de ventas'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Actualizar historial',
            icon: const Icon(Icons.refresh),
            onPressed: ventas.cargarHistorial,
          ),
        ],
      ),
      body: ventas.historialVentas.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Todavía no hay ventas registradas.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total vendido hoy',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatoMoneda.format(ventas.totalVendidoHoy),
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Ventas realizadas (${ventas.historialVentas.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...ventas.historialVentas.map((venta) {
                  final String nombre =
                      venta['nombre_producto']?.toString() ?? 'Producto';

                  final int cantidad =
                      (venta['cantidad'] as num).toInt();

                  final double precio =
                      (venta['precio_unitario'] as num).toDouble();

                  final double total =
                      (venta['total'] as num).toDouble();

                  final String medioPago =
                      venta['medio_pago']?.toString() ?? 'No especificado';

                  final String fecha =
                      venta['fecha']?.toString() ?? '';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.receipt_long,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  nombre,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          _DatoVenta(
                            titulo: 'Cantidad',
                            valor: cantidad.toString(),
                          ),
                          _DatoVenta(
                            titulo: 'Precio unitario',
                            valor: _formatoMoneda.format(precio),
                          ),
                          _DatoVenta(
                            titulo: 'Total',
                            valor: _formatoMoneda.format(total),
                            destacado: true,
                          ),
                          _DatoVenta(
                            titulo: 'Medio de pago',
                            valor: medioPago,
                          ),
                          _DatoVenta(
                            titulo: 'Fecha',
                            valor: _formatearFecha(fecha),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

class _DatoVenta extends StatelessWidget {
  final String titulo;
  final String valor;
  final bool destacado;

  const _DatoVenta({
    required this.titulo,
    required this.valor,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight:
                    destacado ? FontWeight.bold : FontWeight.normal,
                color: destacado ? Colors.green : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
