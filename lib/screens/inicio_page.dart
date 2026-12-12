
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../widgets/tarjeta_resumen.dart';
import 'productos_page.dart';
import 'registrar_venta_page.dart';
import 'historial_ventas_page.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

void _abrirPantalla(BuildContext context, String titulo) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) {
      if (titulo == 'Productos') {
  return const ProductosPage();
}

if (titulo == 'Registrar venta') {
  return const RegistrarVentaPage();
}
if (titulo == 'Historial de ventas') {
  return const HistorialVentasPage();
}
        return PantallaDestino(titulo: titulo);
      },
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    final productos = context.watch<ProductoProvider>();
    final ventas = context.watch<VentaProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ventas - Cafetería SENA'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Panel principal',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Resumen general de la cafetería.'),
            const SizedBox(height: 20),

            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                TarjetaResumen(
                  titulo: 'Productos activos',
                  valor: '${productos.totalActivos}',
                  icono: Icons.inventory_2,
                  color: Colors.green,
                ),
                TarjetaResumen(
                  titulo: 'Productos con stock bajo o agotados',
                  valor: '${productos.conStockBajo}',
                  icono: Icons.warning_amber,
                  color: Colors.orange,
                ),
                TarjetaResumen(
                  titulo: 'Ventas de hoy',
                  valor: '\$${ventas.totalVendidoHoy.toStringAsFixed(0)}',
                  icono: Icons.point_of_sale,
                  color: Colors.blue,
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              'Menú principal',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),

            _BotonNavegacion(
              titulo: 'Productos',
              descripcion: 'Consultar y administrar productos',
              icono: Icons.inventory_2,
              onTap: () => _abrirPantalla(context, 'Productos'),
            ),

            _BotonNavegacion(
              titulo: 'Registrar venta',
              descripcion: 'Registrar una nueva venta',
              icono: Icons.point_of_sale,
              onTap: () => _abrirPantalla(context, 'Registrar venta'),
            ),

            _BotonNavegacion(
              titulo: 'Historial de ventas',
              descripcion: 'Consultar las ventas realizadas',
              icono: Icons.history,
              onTap: () => _abrirPantalla(context, 'Historial de ventas'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BotonNavegacion extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final IconData icono;
  final VoidCallback onTap;

  const _BotonNavegacion({
    required this.titulo,
    required this.descripcion,
    required this.icono,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icono, color: Colors.green, size: 30),
        title: Text(titulo),
        subtitle: Text(descripcion),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

class PantallaDestino extends StatelessWidget {
  final String titulo;

  const PantallaDestino({
    super.key,
    required this.titulo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
      ),
      body: Center(
        child: Text(
          'Aquí se desarrollará la pantalla de $titulo.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
