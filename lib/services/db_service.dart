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

  // Método para verificar la conexión a la base de datos
  static Future<bool> verificarConexion() async {
    try {
      final db = await database;
      await db.query('movimientos', limit: 1);
      print("✅ Conexión a la base de datos exitosa");
      return true;
    } catch (e) {
      print("❌ Error de conexión a la base de datos: $e");
      return false;
    }
  }

  // Inicializa la base de datos
  static Future<Database> initDB() async {
    try {
      // Ruta donde se guardará el archivo de la base de datos
      String path = join(await getDatabasesPath(), 'finanzas.db');
      print("📁 Ruta de la base de datos: $path");

      return await openDatabase(
        path,
        version: 3,

        onCreate: (db, version) async {
          print("🆕 Creando base de datos por primera vez...");
          
          // IMPORTANTE: NO usar comentarios dentro de la sentencia SQL
          await db.execute('''
            CREATE TABLE movimientos(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              tipo TEXT,
              descripcion TEXT,
              monto REAL,
              categoria TEXT,
              fecha TEXT
            )
          ''');
          
          // Insertar datos de ejemplo
          await db.insert('movimientos', {
            'tipo': 'ingreso',
            'descripcion': 'Salario inicial',
            'monto': 1500.00,
            'categoria': 'Salario',
            'fecha': DateTime.now().toIso8601String(),
          });
          
          await db.insert('movimientos', {
            'tipo': 'gasto',
            'descripcion': 'Compra de prueba',
            'monto': 50.00,
            'categoria': 'Comida',
            'fecha': DateTime.now().toIso8601String(),
          });
          
          print("✅ Base de datos creada exitosamente con datos de ejemplo");
        },

        onUpgrade: (db, oldVersion, newVersion) async {
          print("🔄 Actualizando base de datos de versión $oldVersion a $newVersion");
          
          if (oldVersion < 2) {
            print("📌 Agregando columna categoria...");
            await db.execute(
              "ALTER TABLE movimientos ADD COLUMN categoria TEXT",
            );
          }
          
          if (oldVersion < 3) {
            print("📌 Agregando columna fecha...");
            await db.execute(
              "ALTER TABLE movimientos ADD COLUMN fecha TEXT",
            );
            await db.execute(
              "UPDATE movimientos SET fecha = datetime('now') WHERE fecha IS NULL",
            );
          }
          
          print("✅ Base de datos actualizada exitosamente");
        },
        
        onOpen: (db) {
          print("🔓 Base de datos abierta correctamente");
        },
      );
    } catch (e) {
      print("❌ Error al inicializar la base de datos: $e");
      rethrow;
    }
  }
}