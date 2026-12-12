
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../models/venta.dart';
import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';

class RegistrarVentaPage extends StatefulWidget {
  const RegistrarVentaPage({super.key});

  @override
  State<RegistrarVentaPage> createState() => _RegistrarVentaPageState();
}

class _RegistrarVentaPageState extends State<RegistrarVentaPage> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController(text: '1');

  List<Producto> _productos = [];
  Producto? _productoSeleccionado;

  String _medioPago = 'Efectivo';
  bool _cargando = true;
  bool _guardando = false;

  final NumberFormat _formatoMoneda =
      NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

  int get _cantidad => int.tryParse(_cantidadController.text) ?? 0;

  double get _total {
    if (_productoSeleccionado == null || _cantidad <= 0) {
      return 0;
    }

    return _productoSeleccionado!.precio * _cantidad;
  }

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }

  Future<void> _cargarProductos() async {
    try {
      final productos = await DatabaseHelper.obtenerProductosParaVenta();

      if (!mounted) return;

      setState(() {
        _productos = productos;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar productos: $e')),
      );
    }
  }

  Future<void> _guardarVenta() async {
    if (!_formKey.currentState!.validate()) return;

    if (_productoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un producto para continuar.'),
        ),
      );
      return;
    }

    if (_cantidad > _productoSeleccionado!.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La cantidad supera el stock disponible.'),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      final fecha = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      final venta = Venta(
        productoId: _productoSeleccionado!.id!,
        cantidad: _cantidad,
        precioUnitario: _productoSeleccionado!.precio,
        total: _total,
        metodoPago: _medioPago,
        fecha: fecha,
      );

      final productoProvider = context.read<ProductoProvider>();
      final ventaProvider = context.read<VentaProvider>();

      await ventaProvider.registrarVenta(venta, productoProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Venta registrada correctamente.'),
          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        _productoSeleccionado = null;
        _cantidadController.text = '1';
        _medioPago = 'Efectivo';
      });

      await _cargarProductos();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No fue posible registrar la venta: $e'),
          backgroundColor: Colors.red,
        ),
      );

      await _cargarProductos();
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar venta'),
        centerTitle: true,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _productos.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 60,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No hay productos disponibles para vender.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _cargarProductos,
                          child: const Text('Actualizar'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Información de la venta',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 20),

                        DropdownButtonFormField<Producto>(
                          initialValue: _productoSeleccionado,
                          decoration: const InputDecoration(
                            labelText: 'Seleccionar producto',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.inventory_2),
                          ),
                          isExpanded: true,
                          items: _productos.map((producto) {
                            return DropdownMenuItem<Producto>(
                              value: producto,
                              child: Text(
                                '${producto.nombre} - ${_formatoMoneda.format(producto.precio)}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (producto) {
                            setState(() {
                              _productoSeleccionado = producto;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Selecciona un producto.';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        if (_productoSeleccionado != null) ...[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _productoSeleccionado!.nombre,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Categoría: ${_productoSeleccionado!.categoria}',
                                  ),
                                  Text(
                                    'Precio unitario: ${_formatoMoneda.format(_productoSeleccionado!.precio)}',
                                  ),
                                  Text(
                                    'Stock disponible: ${_productoSeleccionado!.stock} ${_productoSeleccionado!.unidad}',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        TextFormField(
                          controller: _cantidadController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Cantidad',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.numbers),
                          ),
                          onChanged: (_) {
                            setState(() {});
                          },
                          validator: (value) {
                            final cantidad = int.tryParse(value ?? '');

                            if (cantidad == null || cantidad <= 0) {
                              return 'Ingresa una cantidad válida.';
                            }

                            if (_productoSeleccionado != null &&
                                cantidad > _productoSeleccionado!.stock) {
                              return 'La cantidad supera el stock disponible.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        DropdownButtonFormField<String>(
                          initialValue: _medioPago,
                          decoration: const InputDecoration(
                            labelText: 'Medio de pago',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.payment),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Efectivo',
                              child: Text('Efectivo'),
                            ),
                            DropdownMenuItem(
                              value: 'Transferencia',
                              child: Text('Transferencia'),
                            ),
                            DropdownMenuItem(
                              value: 'Tarjeta',
                              child: Text('Tarjeta'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _medioPago = value;
                              });
                            }
                          },
                        ),

                        const SizedBox(height: 24),

                        Card(
                          color: Colors.green.withValues(alpha: 0.10),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'TOTAL DE LA VENTA',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _formatoMoneda.format(_total),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _guardando || _productos.isEmpty
                                ? null
                                : _guardarVenta,
                            icon: _guardando
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.save),
                            label: Text(
                              _guardando
                                  ? 'Registrando venta...'
                                  : 'Guardar venta',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
