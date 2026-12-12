
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../providers/producto_provider.dart';

class ProductoFormPage extends StatefulWidget {
  final Producto? producto;

  const ProductoFormPage({
    super.key,
    this.producto,
  });

  @override
  State<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends State<ProductoFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreController;
  late final TextEditingController _precioController;
  late final TextEditingController _stockController;

  String? _categoria;
  String? _unidad;
  bool _guardando = false;

  final List<String> _categorias = [
    'Bebidas',
    'Comidas',
    'Snacks',
    'Otros',
  ];

  final List<String> _unidades = [
    'Unidad',
    'Botella',
    'Paquete',
    'Porción',
  ];

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();

    final producto = widget.producto;

    _nombreController = TextEditingController(
      text: producto?.nombre ?? '',
    );

    _precioController = TextEditingController(
      text: producto?.precio.toString() ?? '',
    );

    _stockController = TextEditingController(
      text: producto?.stock.toString() ?? '',
    );

    _categoria = producto?.categoria;
    _unidad = producto?.unidad;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  String? _validarNombre(String? valor) {
    final nombre = valor?.trim() ?? '';

    if (nombre.isEmpty) {
      return 'Ingresa el nombre del producto.';
    }

    if (nombre.length < 3) {
      return 'El nombre debe tener mínimo 3 caracteres.';
    }

    final proveedor = context.read<ProductoProvider>();

    final existe = proveedor.productos.any((producto) {
      return producto.nombre.toLowerCase() == nombre.toLowerCase() &&
          producto.id != widget.producto?.id;
    });

    if (existe) {
      return 'Ya existe un producto con ese nombre.';
    }

    return null;
  }

  String? _validarPrecio(String? valor) {
    final precio = double.tryParse(
      (valor ?? '').trim().replaceAll(',', '.'),
    );

    if (precio == null) {
      return 'Ingresa un precio válido.';
    }

    if (precio <= 0) {
      return 'El precio debe ser mayor que cero.';
    }

    return null;
  }

  String? _validarStock(String? valor) {
    final stock = int.tryParse((valor ?? '').trim());

    if (stock == null) {
      return 'Ingresa una cantidad entera.';
    }

    if (stock < 0) {
      return 'El stock no puede ser negativo.';
    }

    return null;
  }

  Future<void> _guardarProducto() async {
    if (!_formKey.currentState!.validate()) return;

    if (_categoria == null || _unidad == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona la categoría y la unidad.'),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    final proveedor = context.read<ProductoProvider>();

    final producto = Producto(
      id: widget.producto?.id,
      nombre: _nombreController.text.trim(),
      categoria: _categoria!,
      precio: double.parse(
        _precioController.text.trim().replaceAll(',', '.'),
      ),
      stock: int.parse(_stockController.text.trim()),
      unidad: _unidad!,
      activo: widget.producto?.activo ?? true,
    );

    try {
      if (_esEdicion) {
        await proveedor.actualizarProducto(producto);
      } else {
        await proveedor.agregarProducto(producto);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? 'Producto actualizado correctamente.'
                : 'Producto registrado correctamente.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('No se pudo guardar el producto: $e'),
        ),
      );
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
        title: Text(
          _esEdicion ? 'Editar producto' : 'Registrar producto',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _esEdicion
                    ? 'Modificar información del producto'
                    : 'Ingresa la información del nuevo producto',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nombreController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder(),
                ),
                validator: _validarNombre,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _categorias.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _categoria = valor;
                  });
                },
                validator: (valor) {
                  return valor == null
                      ? 'Selecciona una categoría.'
                      : null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _precioController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  prefixText: '\$ ',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: _validarPrecio,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cantidad en stock',
                  prefixIcon: Icon(Icons.numbers),
                  border: OutlineInputBorder(),
                ),
                validator: _validarStock,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _unidad,
                decoration: const InputDecoration(
                  labelText: 'Unidad de medida',
                  prefixIcon: Icon(Icons.straighten),
                  border: OutlineInputBorder(),
                ),
                items: _unidades.map((unidad) {
                  return DropdownMenuItem(
                    value: unidad,
                    child: Text(unidad),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _unidad = valor;
                  });
                },
                validator: (valor) {
                  return valor == null
                      ? 'Selecciona una unidad.'
                      : null;
                },
              ),
              const SizedBox(height: 28),

              FilledButton.icon(
                onPressed: _guardando ? null : _guardarProducto,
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
                  _guardando ? 'Guardando...' : 'Guardar producto',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
