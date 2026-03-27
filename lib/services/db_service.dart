import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// Servicio encargado de manejar SQLite
// Implementa el patrón Singleton para tener una única instancia de la base de datos
class DBService {

  static Database? _database; // Instancia única de la base de datos

  // Getter singleton: asegura una sola instancia de la BD
  // Si ya existe la instancia la retorna, si no la inicializa
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  // Inicializa la base de datos
  static Future<Database> initDB() async {

    // Ruta donde se guardará el archivo de la base de datos
    String path = join(await getDatabasesPath(), 'finanzas.db');

    // Abre (o crea si no existe) la base de datos
    return await openDatabase(
      path,
      version: 3, // Versión actual de la BD, incrementada para añadir columnas categoria y fecha

      // Se ejecuta solo la primera vez que se crea la base de datos
      onCreate: (db, version) async {

        // Creación de la tabla 'movimientos' con todos sus campos
        await db.execute('''
          CREATE TABLE movimientos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,  // Identificador único autoincremental
            tipo TEXT,                             // Tipo: 'ingreso' o 'gasto'
            descripcion TEXT,                      // Descripción del movimiento
            monto REAL,                            // Monto como número decimal
            categoria TEXT,                        // Categoría del movimiento
            fecha TEXT                             // Fecha en formato ISO 8601
          )
        ''');
      },

      // Migración para actualizar versiones anteriores
      // Se ejecuta cuando la versión existente es menor que la nueva versión
      onUpgrade: (db, oldVersion, newVersion) async {
        // Migración de versión 1 a 2: agregar columna categoria
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE movimientos ADD COLUMN categoria TEXT",
          );
        }
        // Migración de versión 2 a 3: agregar columna fecha
        if (oldVersion < 3) {
          await db.execute(
            "ALTER TABLE movimientos ADD COLUMN fecha TEXT",
          );
          // Inicializa la fecha actual para registros antiguos que no tengan fecha
          await db.execute(
            "UPDATE movimientos SET fecha = datetime('now') WHERE fecha IS NULL",
          );
        }
      },
    );
  }
}