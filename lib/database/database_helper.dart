
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/producto.dart';
import '../models/venta.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final ruta = await getDatabasesPath();
    final path = join(ruta, 'ventas.db');

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE productos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL COLLATE NOCASE UNIQUE,
            categoria TEXT NOT NULL,
            precio REAL NOT NULL CHECK(precio > 0),
            stock INTEGER NOT NULL CHECK(stock >= 0),
            unidad_medida TEXT NOT NULL,
            activo INTEGER NOT NULL DEFAULT 1
              CHECK(activo IN (0, 1))
          )
        ''');

        await db.execute('''
          CREATE TABLE ventas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            producto_id INTEGER NOT NULL,
            cantidad INTEGER NOT NULL CHECK(cantidad > 0),
            precio_unitario REAL NOT NULL CHECK(precio_unitario > 0),
            total REAL NOT NULL CHECK(total > 0),
            medio_pago TEXT NOT NULL,
            fecha TEXT NOT NULL,
            FOREIGN KEY (producto_id)
              REFERENCES productos(id)
              ON DELETE RESTRICT
          )
        ''');
      },
    );
  }

  // Consultar productos y buscar por nombre.
  static Future<List<Producto>> obtenerProductos({
    String filtro = '',
  }) async {
    final db = await instance.database;

    final resultado = await db.query(
      'productos',
      where: filtro.isEmpty ? null : 'nombre LIKE ?',
      whereArgs: filtro.isEmpty ? null : ['%$filtro%'],
      orderBy: 'nombre COLLATE NOCASE ASC',
    );

    return resultado.map((mapa) => Producto.fromMap(mapa)).toList();
  }

  // Insertar un producto.
  static Future<void> insertarProducto(Producto producto) async {
    final db = await instance.database;

    await db.insert(
      'productos',
      producto.toMap()..remove('id'),
    );
  }

  // Actualizar un producto.
  static Future<void> actualizarProducto(Producto producto) async {
    final db = await instance.database;

    await db.update(
      'productos',
      producto.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  // Contar las ventas asociadas a un producto.
  static Future<int> contarVentasProducto(int id) async {
    final db = await instance.database;

    final resultado = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM ventas WHERE producto_id = ?',
      [id],
    );

    return Sqflite.firstIntValue(resultado) ?? 0;
  }

  // Eliminar un producto.
  static Future<void> eliminarProducto(int id) async {
    final db = await instance.database;

    await db.delete(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
// Desactivar un producto.
static Future<void> desactivarProducto(int id) async {
  final db = await instance.database;

  await db.update(
    'productos',
    {'activo': 0},
    where: 'id = ?',
    whereArgs: [id],
  );
}
  // Consultar productos disponibles para vender.
  static Future<List<Producto>> obtenerProductosParaVenta() async {
    final db = await instance.database;

    final resultado = await db.query(
      'productos',
      where: 'activo = 1 AND stock > 0',
      orderBy: 'nombre COLLATE NOCASE ASC',
    );

    return resultado.map((mapa) => Producto.fromMap(mapa)).toList();
  }

  // Registrar una venta y descontar el inventario.
  static Future<void> registrarVenta(Venta venta) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      final productos = await txn.query(
        'productos',
        columns: ['stock', 'precio', 'activo'],
        where: 'id = ?',
        whereArgs: [venta.productoId],
      );

      if (productos.isEmpty) {
        throw Exception('El producto no existe.');
      }

      final producto = productos.first;
      final stockActual = producto['stock'] as int;
      final activo = producto['activo'] as int;

      if (activo != 1 || stockActual <= 0) {
        throw Exception('El producto no está disponible para la venta.');
      }

      if (venta.cantidad > stockActual) {
        throw Exception('No hay suficiente stock para esta venta.');
      }

      final precioActual = (producto['precio'] as num).toDouble();

      if (venta.precioUnitario != precioActual) {
        throw Exception('El precio del producto ha cambiado.');
      }

      await txn.insert(
        'ventas',
        venta.toMap()..remove('id'),
      );

      await txn.update(
        'productos',
        {'stock': stockActual - venta.cantidad},
        where: 'id = ?',
        whereArgs: [venta.productoId],
      );
    });
  }

  // Consultar historial de ventas con el nombre del producto.
  static Future<List<Map<String, dynamic>>> obtenerHistorialVentas() async {
    final db = await instance.database;

    return await db.rawQuery('''
      SELECT
        ventas.id,
        ventas.producto_id,
        productos.nombre AS nombre_producto,
        ventas.cantidad,
        ventas.precio_unitario,
        ventas.total,
        ventas.medio_pago,
        ventas.fecha
      FROM ventas
      INNER JOIN productos
        ON ventas.producto_id = productos.id
      ORDER BY ventas.fecha DESC, ventas.id DESC
    ''');
  }

  // Calcular el total vendido en una fecha.
  static Future<double> totalVendidoEnFecha(String fecha) async {
    final db = await instance.database;

    final resultado = await db.rawQuery(
      'SELECT SUM(total) AS total FROM ventas WHERE fecha LIKE ?',
      ['$fecha%'],
    );

    return (resultado.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}
