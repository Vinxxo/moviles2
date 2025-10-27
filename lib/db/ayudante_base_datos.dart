// lib/db/ayudante_base_datos.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/nota.dart';


class AyudanteBaseDatos {
  // 1) Instancia singleton (una sola instancia en toda la app)
  AyudanteBaseDatos._privateConstructor();
  static final AyudanteBaseDatos instancia = AyudanteBaseDatos._privateConstructor();

  // 2) Referencia a la base de datos (cached)
  static Database? _database;

  // 3) Getter para obtener la base de datos (la inicializa si hace falta)
  Future<Database> get baseDatos async {
    if (_database != null) return _database!;
    _database = await _inicializarBaseDatos();
    return _database!;
  }

  // 4) Inicializa la base de datos: define ruta y la abre/crea
  Future<Database> _inicializarBaseDatos() async {
    final rutaBaseDatos = await getDatabasesPath(); // ruta típica para bases SQLite
    final ruta = join(rutaBaseDatos, 'mynotas.db');

    return await openDatabase(
      ruta,
      version: 1,
      onCreate: _crearTablas,
    );
  }

  // 5) Crear tablas (se ejecuta solo la primera vez que se crea la DB)
  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        contenido TEXT NOT NULL,
        fecha TEXT NOT NULL
      )
    ''');
  }

  // 6) Insertar una nueva nota -> devuelve el id generado por la BD
  Future<int> insertarNota(Nota nota) async {
    final db = await baseDatos;
    final id = await db.insert('notas', nota.aMapa());
    return id;
  }

  // 7) Obtener todas las notas (ordenadas por id descendente)
  Future<List<Nota>> obtenerNotas() async {
    final db = await baseDatos;
    final resultado = await db.query('notas', orderBy: 'id DESC');
    return resultado.map((mapa) => Nota.desdeMapa(mapa)).toList();
  }

  // 8) Obtener una nota por su id (devuelve null si no existe)
  Future<Nota?> obtenerNotaPorId(int id) async {
    final db = await baseDatos;
    final resultado = await db.query(
      'notas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (resultado.isNotEmpty) {
      return Nota.desdeMapa(resultado.first);
    } else {
      return null;
    }
  }

  // 9) Actualizar una nota existente -> devuelve número de filas afectadas
  Future<int> actualizarNota(Nota nota) async {
    final db = await baseDatos;
    return await db.update(
      'notas',
      nota.aMapa(),
      where: 'id = ?',
      whereArgs: [nota.id],
    );
  }

  // 10) Eliminar una nota por id -> devuelve número de filas eliminadas
  Future<int> eliminarNota(int id) async {
    final db = await baseDatos;
    return await db.delete(
      'notas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 11) Cerrar la base de datos (opcional)
  Future<void> cerrarDB() async {
    final db = await baseDatos;
    await db.close();
    _database = null;
  }
}
