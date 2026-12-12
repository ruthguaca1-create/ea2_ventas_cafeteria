
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Instancia única de la base de datos.
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Obtener la base de datos.
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  // Crear y configurar la base de datos.
  Future<Database> _initDatabase() async {
    final ruta = await getDatabasesPath();
    final path = join(ruta, 'cafeteria_sena.db');

    return await openDatabase(
      path,
      version: 1,

      // Activar las claves foráneas.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      // Crear las tablas.
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE productos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL COLLATE NOCASE UNIQUE,
            categoria TEXT NOT NULL,
            precio REAL NOT NULL CHECK(precio > 0),
            stock INTEGER NOT NULL CHECK(stock >= 0),
            unidad TEXT NOT NULL,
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
            metodo_pago TEXT NOT NULL,
            fecha TEXT NOT NULL,

            FOREIGN KEY (producto_id)
              REFERENCES productos(id)
              ON DELETE RESTRICT
          )
        ''');
      },
    );
  }
}
