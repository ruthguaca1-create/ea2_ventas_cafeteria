
class Producto {
  final int? id;
  final String nombre;
  final String categoria;
  final double precio;
  final int stock;
  final String unidad;
  final bool activo;

  Producto({
    this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.stock,
    required this.unidad,
    this.activo = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'categoria': categoria,
      'precio': precio,
      'stock': stock,
      'unidad_medida': unidad,
      'activo': activo ? 1 : 0,
    };
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      categoria: map['categoria'] as String,
      precio: (map['precio'] as num).toDouble(),
      stock: map['stock'] as int,
      unidad: map['unidad_medida'] as String,
      activo: map['activo'] == 1,
    );
  }
}
