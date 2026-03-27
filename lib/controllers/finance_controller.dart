import '../services/db_service.dart';

class FinanceController {

  // INSERTAR MOVIMIENTO (ingreso o gasto)
  Future<void> insertarMovimiento(
      String tipo, String descripcion, double monto, String categoria,
      {DateTime? fecha}) async {

    // Obtiene la instancia de la base de datos
    final db = await DBService.database;

    // Inserta un nuevo registro en la tabla 'movimientos'
    await db.insert('movimientos', {
      'tipo': tipo,           // 'ingreso' o 'gasto'
      'descripcion': descripcion,
      'monto': monto,
      'categoria': categoria,
      'fecha': (fecha ?? DateTime.now()).toIso8601String(), // Si no se proporciona fecha, usa la actual
    });
  }

  // ACTUALIZAR MOVIMIENTO EXISTENTE
  Future<void> actualizarMovimiento(int id, String tipo, String descripcion,
      double monto, String categoria,
      {DateTime? fecha}) async {
    // Obtiene la instancia de la base de datos
    final db = await DBService.database;
    
    // Actualiza el registro con el ID especificado
    await db.update(
      'movimientos',
      {
        'tipo': tipo,
        'descripcion': descripcion,
        'monto': monto,
        'categoria': categoria,
        'fecha': (fecha ?? DateTime.now()).toIso8601String(),
      },
      where: 'id = ?',      // Condición para encontrar el registro
      whereArgs: [id],      // Valor del ID para la condición
    );
  }

  // ELIMINAR MOVIMIENTO
  Future<void> eliminarMovimiento(int id) async {
    // Obtiene la instancia de la base de datos
    final db = await DBService.database;
    
    // Elimina el registro con el ID especificado
    await db.delete('movimientos', where: 'id = ?', whereArgs: [id]);
  }

  // OBTENER TODOS LOS MOVIMIENTOS
  Future<List<Map<String, dynamic>>> obtenerMovimientos() async {
    // Obtiene la instancia de la base de datos
    final db = await DBService.database;

    // Consulta todos los registros de la tabla 'movimientos'
    return await db.query('movimientos');
  }

  // Agrupa montos por categoría para un tipo dado
  Map<String, double> agruparPorCategoria(
      List<Map<String, dynamic>> data, String tipo) {
    // Filtra los movimientos por el tipo especificado (ingreso o gasto)
    final filtrados = data.where((e) => e['tipo'] == tipo);
    Map<String, double> acumulado = {};

    // Itera sobre cada movimiento filtrado
    for (var item in filtrados) {
      // Obtiene y limpia la categoría, si está vacía o es nula usa 'General'
      String? categoria = (item['categoria'] as String?)?.trim();
      final String cat = (categoria != null && categoria.isNotEmpty)
          ? categoria
          : 'General';

      // Obtiene el monto como double
      final double monto = (item['monto'] as num?)?.toDouble() ?? 0;
      
      // Acumula el monto en la categoría correspondiente
      acumulado[cat] = (acumulado[cat] ?? 0) + monto;
    }
    return acumulado;
  }

  // CALCULAR TOTAL DE INGRESOS
  double totalIngresos(List<Map<String, dynamic>> data) {
    return data
        .where((e) => e['tipo'] == 'ingreso') // Filtra ingresos
        .fold(0.0, (sum, item) => sum + item['monto']); // Suma montos
  }

  // CALCULAR TOTAL DE GASTOS
  double totalGastos(List<Map<String, dynamic>> data) {
    return data
        .where((e) => e['tipo'] == 'gasto') // Filtra gastos
        .fold(0.0, (sum, item) => sum + item['monto']); // Suma montos
  }

  // CALCULAR BALANCE (SOBRANTE)
  double getBalance(List<Map<String, dynamic>> data) {
    // Calcula el total de ingresos
    final ingresos = totalIngresos(data);
    // Calcula el total de gastos
    final gastos = totalGastos(data);

    // Retorna la diferencia (ingresos - gastos)
    return ingresos - gastos; // Resultado final
  }

  // OBTENER MAYOR CATEGORÍA (ingreso o gasto) usando campo categoria
  Map<String, dynamic>? getMayorCategoria(
      List<Map<String, dynamic>> data, String tipo) {

    // Filtrar solo tipo solicitado
    final filtrados = data.where((e) => e['tipo'] == tipo);

    // Si no hay datos, retornar null
    if (filtrados.isEmpty) return null;

    // Agrupar por categoria (fallback 'General' si viene nulo)
    Map<String, double> acumulado = {};

    // Itera sobre los movimientos filtrados
    for (var item in filtrados) {
      // Obtiene y limpia la categoría
      String? categoria = (item['categoria'] as String?)?.trim();
      final String cat = (categoria != null && categoria.isNotEmpty)
          ? categoria
          : 'General';

      // Acumula los montos por categoría
      if (acumulado.containsKey(cat)) {
        acumulado[cat] = acumulado[cat]! + item['monto'];
      } else {
        acumulado[cat] = item['monto'];
      }
    }

    // Buscar la categoría con mayor monto acumulado
    String mayorCat = '';
    double mayorMonto = 0.0;

    // Recorre todas las categorías para encontrar la de mayor monto
    acumulado.forEach((key, value) {
      if (value > mayorMonto) {
        mayorMonto = value;
        mayorCat = key;
      }
    });

    // Retorna un mapa con la categoría y su monto total
    return {
      'categoria': mayorCat,
      'monto': mayorMonto,
    };
  }

  // Filtra por periodo (semana, mes, anio, todo)
  List<Map<String, dynamic>> filtrarPorPeriodo(
      List<Map<String, dynamic>> data, String periodo) {
    // Si el periodo es 'todo', retorna todos los datos sin filtrar
    if (periodo == 'todo') return data;

    DateTime ahora = DateTime.now();
    bool Function(DateTime) matcher;

    // Define la función de filtrado según el periodo seleccionado
    switch (periodo) {
      case 'semana':
        // Calcula el inicio de la semana actual (lunes)
        final inicio = ahora.subtract(Duration(days: ahora.weekday - 1));
        matcher = (d) => !d.isBefore(DateTime(inicio.year, inicio.month, inicio.day));
        break;
      case 'mes':
        // Filtra por el mes actual
        matcher = (d) => d.year == ahora.year && d.month == ahora.month;
        break;
      case 'anio':
        // Filtra por el año actual
        matcher = (d) => d.year == ahora.year;
        break;
      default:
        return data;
    }

    // Aplica el filtro a los datos
    return data.where((e) {
      final dt = _parseFecha(e);
      return matcher(dt);
    }).toList();
  }

  // Totales comparativos actual vs mes anterior por tipo
  Map<String, double> comparativoMensual(
      List<Map<String, dynamic>> data, String tipo) {
    DateTime ahora = DateTime.now();
    // Calcula el inicio del mes actual
    DateTime inicioMesActual = DateTime(ahora.year, ahora.month, 1);
    // Calcula el inicio del mes anterior
    DateTime inicioMesPrevio =
        DateTime(ahora.month == 1 ? ahora.year - 1 : ahora.year,
            ahora.month == 1 ? 12 : ahora.month - 1, 1);
    // Calcula el fin del mes anterior
    DateTime finMesPrevio = inicioMesActual.subtract(const Duration(days: 1));

    double totalActual = 0;
    double totalPrevio = 0;

    // Itera sobre los movimientos del tipo especificado
    for (var item in data.where((e) => e['tipo'] == tipo)) {
      DateTime dt = _parseFecha(item);
      final monto = (item['monto'] as num?)?.toDouble() ?? 0;

      // Suma al total del mes actual si la fecha es desde inicio del mes actual
      if (!dt.isBefore(inicioMesActual)) {
        totalActual += monto;
      } 
      // Suma al total del mes anterior si la fecha está dentro de ese rango
      else if (!dt.isBefore(inicioMesPrevio) && !dt.isAfter(finMesPrevio)) {
        totalPrevio += monto;
      }
    }

    // Retorna un mapa con los totales comparativos
    return {
      'actual': totalActual,
      'previo': totalPrevio,
    };
  }

  // Función auxiliar para parsear fechas desde el mapa de datos
  DateTime _parseFecha(Map item) {
    final raw = item['fecha'] as String?;
    // Si la fecha es nula o vacía, retorna la fecha actual
    if (raw == null || raw.isEmpty) return DateTime.now();
    // Intenta parsear la fecha, si falla retorna la fecha actual
    return DateTime.tryParse(raw) ?? DateTime.now();
  }
}