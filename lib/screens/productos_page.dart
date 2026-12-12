
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../providers/producto_provider.dart';
import '../widgets/etiqueta_stock.dart';
import 'producto_form_page.dart';

class ProductosPage extends StatefulWidget {
  const ProductosPage({super.key});

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final TextEditingController _busquedaController =
      TextEditingController();

  String _categoriaSeleccionada = 'Todas';
  String _textoBusqueda = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductoProvider>().cargarProductos();
    });
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario({Producto? producto}) async {
    final proveedor = context.read<ProductoProvider>();

    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductoFormPage(
          producto: producto,
        ),
      ),
    );

    if (resultado == true && mounted) {
      await proveedor.cargarProductos();
    }
  }

  Future<void> _confirmarEliminacion(Producto producto) async {
    final proveedor = context.read<ProductoProvider>();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Estás seguro de que deseas eliminar ${producto.nombre}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (confirmar != true || producto.id == null) return;

    try {
      await proveedor.eliminarProducto(producto.id!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Producto eliminado correctamente.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final tieneVentas =
          error.toString().contains('ventas registradas');

      if (!tieneVentas) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
        return;
      }

      final desactivar = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No se puede eliminar'),
          content: Text(
            '${producto.nombre} tiene ventas registradas. '
            'No se puede eliminar, pero puedes desactivarlo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Desactivar'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      if (desactivar == true) {
        try {
          await proveedor.desactivarProducto(producto.id!);

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Producto desactivado correctamente.'),
            ),
          );
        } catch (error) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final proveedor = context.watch<ProductoProvider>();

    final categorias = <String>{
      'Todas',
      ...proveedor.productos.map(
        (producto) => producto.categoria,
      ),
    }.toList()
      ..sort();

    final productosFiltrados = proveedor.productos.where((producto) {
      final coincideNombre = producto.nombre
          .toLowerCase()
          .contains(_textoBusqueda.toLowerCase());

      final coincideCategoria =
          _categoriaSeleccionada == 'Todas' ||
          producto.categoria == _categoriaSeleccionada;

      return coincideNombre && coincideCategoria;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _busquedaController,
                  decoration: InputDecoration(
                    labelText: 'Buscar producto',
                    hintText: 'Escribe el nombre del producto',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _busquedaController.clear();
                        setState(() {
                          _textoBusqueda = '';
                        });
                      },
                      icon: const Icon(Icons.clear),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (valor) {
                    setState(() {
                      _textoBusqueda = valor;
                    });
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _categoriaSeleccionada,
                  decoration: InputDecoration(
                    labelText: 'Filtrar por categoría',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: categorias.map((categoria) {
                    return DropdownMenuItem<String>(
                      value: categoria,
                      child: Text(categoria),
                    );
                  }).toList(),
                  onChanged: (valor) {
                    if (valor == null) return;

                    setState(() {
                      _categoriaSeleccionada = valor;
                    });
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _resumen(
                    'Productos activos',
                    proveedor.totalActivos.toString(),
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _resumen(
                    'Stock bajo',
                    proveedor.conStockBajo.toString(),
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: proveedor.cargando
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : productosFiltrados.isEmpty
                    ? const Center(
                        child: Text(
                          'No se encontraron productos.',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: proveedor.cargarProductos,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: productosFiltrados.length,
                          itemBuilder: (context, index) {
                            final producto =
                                productosFiltrados[index];

                            return Card(
                              margin: const EdgeInsets.only(
                                bottom: 12,
                              ),
                              child: ListTile(
                                contentPadding:
                                    const EdgeInsets.all(12),
                                onTap: producto.activo
                                    ? () => _abrirFormulario(
                                          producto: producto,
                                        )
                                    : null,
                                title: Text(
                                  producto.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding:
                                      const EdgeInsets.only(top: 8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Categoría: ${producto.categoria}',
                                      ),
                                      Text(
                                        'Precio: \$${producto.precio}',
                                      ),
                                      Text(
                                        'Unidad: ${producto.unidad}',
                                      ),
                                      Text(
                                        'Stock: ${producto.stock}',
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          EtiquetaStock(
                                            stock: producto.stock,
                                          ),
                                          if (!producto.activo) ...[
                                            const SizedBox(width: 8),
                                            const Text(
                                              'Inactivo',
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontWeight:
                                                    FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (opcion) {
                                    if (opcion == 'editar') {
                                      _abrirFormulario(
                                        producto: producto,
                                      );
                                    } else if (opcion == 'eliminar') {
                                      _confirmarEliminacion(
                                        producto,
                                      );
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    if (producto.activo)
                                      const PopupMenuItem(
                                        value: 'editar',
                                        child: Text('Editar'),
                                      ),
                                    const PopupMenuItem(
                                      value: 'eliminar',
                                      child: Text('Eliminar'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _resumen(String titulo, String cantidad, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cantidad,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
