
import 'package:flutter/material.dart';
import 'database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await DatabaseHelper.instance.database;

  final tablas = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  );

  runApp(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Prueba de base de datos'),
        ),
        body: Center(
          child: Text(
            'Base de datos creada correctamente.\n'
            'Tablas: ${tablas.map((t) => t['name']).join(', ')}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
