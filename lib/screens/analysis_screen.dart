import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../controllers/finance_controller.dart';

// Pantalla de análisis y estadísticas financieras
class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  // Controlador para acceder a las funciones de finanzas
  final controller = FinanceController();
  // Periodo seleccionado para filtrar (semana, mes, año, todo)
  String periodo = 'mes';
  // Categorías seleccionadas para mostrar detalles
  String? selectedIngreso;
  String? selectedGasto;
  // Datos totales y filtrados
  List<Map<String, dynamic>> dataTotal = const [];
  List<Map<String, dynamic>> dataFiltrada = const [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Estadísticas"),
      ),
      // FutureBuilder para cargar datos asíncronamente
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: controller.obtenerMovimientos(),
        builder: (context, snapshot) {
          // Muestra error si ocurre algún problema
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Error al cargar datos"),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text("Reintentar"),
                  ),
                ],
              ),
            );
          }

          // Muestra indicador de carga mientras se obtienen los datos
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // Asigna los datos obtenidos
          dataTotal = snapshot.data!;
          dataFiltrada = controller.filtrarPorPeriodo(dataTotal, periodo);

          // Agrupa datos por categoría para ingresos y gastos
          final ingresosCat = controller.agruparPorCategoria(dataFiltrada, 'ingreso');
          final gastosCat = controller.agruparPorCategoria(dataFiltrada, 'gasto');

          // Obtiene comparativos mensuales
          final compIng = controller.comparativoMensual(dataTotal, 'ingreso');
          final compGas = controller.comparativoMensual(dataTotal, 'gasto');

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filtro de periodo
                Row(
                  children: [
                    const Icon(Icons.filter_alt_outlined),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: periodo,
                      items: const [
                        DropdownMenuItem(value: 'semana', child: Text("Semana")),
                        DropdownMenuItem(value: 'mes', child: Text("Mes")),
                        DropdownMenuItem(value: 'anio', child: Text("Año")),
                        DropdownMenuItem(value: 'todo', child: Text("Todo")),
                      ],
                      onChanged: (v) => setState(() => periodo = v ?? 'mes'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Sección de gastos por categoría
                _Section(
                  title: "Gastos por categoría",
                  child: _PieAndLegend(
                    data: gastosCat,
                    color: const Color(0xFFDC2626),
                    emptyLabel: "Sin gastos en el periodo",
                    selected: selectedGasto,
                    onSelect: (cat) => setState(() => selectedGasto = cat),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Sección de ingresos por categoría
                _Section(
                  title: "Ingresos por categoría",
                  child: _PieAndLegend(
                    data: ingresosCat,
                    color: const Color(0xFF16A34A),
                    emptyLabel: "Sin ingresos en el periodo",
                    selected: selectedIngreso,
                    onSelect: (cat) => setState(() => selectedIngreso = cat),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Sección de comparativa mensual
                _Section(
                  title: "Comparativa mensual",
                  child: _ComparativoMensual(
                    ingresos: compIng,
                    gastos: compGas,
                  ),
                ),
                
                // Muestra movimientos de la categoría seleccionada
                if (selectedGasto != null || selectedIngreso != null) ...[
                  const SizedBox(height: 12),
                  _Section(
                    title: "Movimientos de la categoría seleccionada",
                    child: _SelectedList(
                      data: dataFiltrada,
                      categoria: selectedGasto ?? selectedIngreso!,
                      tipo: selectedGasto != null ? 'gasto' : 'ingreso',
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// Widget que muestra los movimientos de una categoría seleccionada
class _SelectedList extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final String categoria;
  final String tipo;

  const _SelectedList({
    required this.data,
    required this.categoria,
    required this.tipo,
  });

  @override
  Widget build(BuildContext context) {
    // Filtra los movimientos por tipo y categoría
    final filtered = data.where((e) {
      final cat = (e['categoria'] as String?) ?? '';
      return e['tipo'] == tipo && cat == categoria;
    }).toList();

    if (filtered.isEmpty) {
      return const Text("Sin movimientos en la categoría.");
    }

    // Muestra la lista de movimientos
    return Column(
      children: filtered.map((e) {
        final monto = (e['monto'] as num?)?.toDouble() ?? 0;
        final fecha = (e['fecha'] as String?) ?? '';
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(e['descripcion'] ?? ''),
          subtitle: Text("${tipo == 'ingreso' ? 'Ingreso' : 'Gasto'} · $fecha"),
          trailing: Text(
            "\$${monto.toStringAsFixed(2)}",
            style: TextStyle(
                color: tipo == 'ingreso'
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFDC2626),
                fontWeight: FontWeight.w700),
          ),
        );
      }).toList(),
    );
  }
}

// Widget de sección con tarjeta y título
class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

// Widget que combina gráfico de pastel y leyenda
class _PieAndLegend extends StatelessWidget {
  final Map<String, double> data;
  final Color color;
  final String emptyLabel;
  final void Function(String)? onSelect;
  final String? selected;

  const _PieAndLegend({
    required this.data,
    required this.color,
    required this.emptyLabel,
    this.onSelect,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Text(emptyLabel);
    }
    // Ordena las entradas por valor descendente
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (p, e) => p + e.value);

    // Genera paleta de colores basada en el color base
    final palette = _buildPalette(color, entries.length);

    return Column(
      children: [
        // Gráfico de pastel
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.22,
          child: GestureDetector(
            onTapUp: (details) {
              // Placeholder para selección por toque en el canvas
            },
            child: CustomPaint(
              painter: _PiePainter(
                entries,
                palette,
                total,
                highlighted: selected == null
                    ? null
                    : entries.indexWhere((e) => e.key == selected),
              ),
              child: Center(
                child: Text(
                  "\$${total.toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Leyenda con porcentajes
        Column(
          children: List.generate(entries.length, (i) {
            final e = entries[i];
            final pct = total == 0 ? 0 : (e.value / total) * 100;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: onSelect == null ? null : () => onSelect!(e.key),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: palette[i],
                        borderRadius: BorderRadius.circular(3),
                        border: selected == e.key
                            ? Border.all(color: Colors.black54, width: 1)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.key, overflow: TextOverflow.ellipsis)),
                    Text("${pct.toStringAsFixed(1)}%"),
                  ],
                ),
              ),
            );
          }),
        )
      ],
    );
  }

  // Construye paleta de colores variando tono, saturación y luminosidad
  List<Color> _buildPalette(Color base, int count) {
    final hslBase = HSLColor.fromColor(base);
    return List.generate(count, (i) {
      final hueShift = (i * 25) % 360;
      final hue = (hslBase.hue + hueShift) % 360;
      final sat = (hslBase.saturation * 0.85).clamp(0.4, 0.9);
      final light = 0.55 + (0.25 * (i / (count == 1 ? 1 : (count - 1))));
      return HSLColor.fromAHSL(1, hue, sat, light.clamp(0.35, 0.8)).toColor();
    });
  }
}

// Painter personalizado para dibujar el gráfico de pastel
class _PiePainter extends CustomPainter {
  final List<MapEntry<String, double>> data;
  final List<Color> palette;
  final double total;
  int? highlighted;

  _PiePainter(this.data, this.palette, this.total, {this.highlighted});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final center = rect.center;
    final radius = math.min(size.width, size.height) / 2 - 8;
    double startRadian = -math.pi / 2;

    final paint = Paint()..style = PaintingStyle.fill;

    // Dibuja cada segmento del pastel
    for (int i = 0; i < data.length; i++) {
      final double sweep =
          total == 0 ? 0.0 : (data[i].value / total) * 2 * math.pi;
      paint.color = palette[i];
      if (highlighted != null && highlighted == i) {
        paint.color = paint.color.withOpacity(0.95);
      }
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startRadian,
        sweep,
        true,
        paint,
      );
      startRadian += sweep;
    }

    // Dibuja círculo interior para efecto donut
    final innerRadius = radius * 0.55;
    final innerPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    canvas.drawCircle(center, innerRadius, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _PiePainter old) =>
      old.data != data ||
      old.palette != palette ||
      old.total != total ||
      old.highlighted != highlighted;
}

// Widget comparativo mensual
class _ComparativoMensual extends StatelessWidget {
  final Map<String, double> ingresos;
  final Map<String, double> gastos;

  const _ComparativoMensual({
    required this.ingresos,
    required this.gastos,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // Calcula el mes anterior
    final previo = DateTime(now.month == 1 ? now.year - 1 : now.year,
        now.month == 1 ? 12 : now.month - 1, 1);
    final actualLabel = "${_mesCorto(now.month)} ${now.year}";
    final previoLabel = "${_mesCorto(previo.month)} ${previo.year}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CompRow(
          label: "Ingresos",
          data: ingresos,
          color: const Color(0xFF16A34A),
          actualLabel: actualLabel,
          previoLabel: previoLabel,
        ),
        const SizedBox(height: 10),
        _CompRow(
          label: "Gastos",
          data: gastos,
          color: const Color(0xFFDC2626),
          actualLabel: actualLabel,
          previoLabel: previoLabel,
        ),
      ],
    );
  }

  // Convierte número de mes a nombre corto
  String _mesCorto(int mes) {
    const nombres = [
      "Ene",
      "Feb",
      "Mar",
      "Abr",
      "May",
      "Jun",
      "Jul",
      "Ago",
      "Sep",
      "Oct",
      "Nov",
      "Dic",
    ];
    return nombres[(mes - 1).clamp(0, 11)];
  }
}

// Fila comparativa para ingresos o gastos
class _CompRow extends StatelessWidget {
  final String label;
  final Map<String, double> data;
  final Color color;
  final String actualLabel;
  final String previoLabel;

  const _CompRow({
    required this.label,
    required this.data,
    required this.color,
    required this.actualLabel,
    required this.previoLabel,
  });

  @override
  Widget build(BuildContext context) {
    final actual = data['actual'] ?? 0;
    final previo = data['previo'] ?? 0;
    final delta = actual - previo;
    final pct = previo == 0 ? null : (delta / previo) * 100;
    final tendenciaColor =
        pct == null ? Colors.grey.shade700 : (delta >= 0 ? color : Colors.red);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            _TrendChip(pct: pct, delta: delta, color: tendenciaColor),
          ],
        ),
        const SizedBox(height: 6),
        // Barras comparativas
        _BarGroup(
          previo: previo,
          actual: actual,
          color: color,
          previoLabel: previoLabel,
          actualLabel: actualLabel,
        ),
        const SizedBox(height: 8),
        Text(
          "Actual: \$${actual.toStringAsFixed(2)} · $actualLabel",
          style: TextStyle(color: tendenciaColor),
        ),
        Text(
          "Previo: \$${previo.toStringAsFixed(2)} · $previoLabel",
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 4),
        Text(
          delta == 0
              ? "Sin variación respecto al mes previo."
              : "${delta >= 0 ? "Sube" : "Baja"} \$${delta.abs().toStringAsFixed(2)} vs $previoLabel"
                  "${pct == null ? "" : " (${pct.abs().toStringAsFixed(1)}%)"}",
          style: TextStyle(fontWeight: FontWeight.w600, color: tendenciaColor),
        ),
      ],
    );
  }

}

// Grupo de barras comparativas
class _BarGroup extends StatelessWidget {
  final double previo;
  final double actual;
  final Color color;
  final String previoLabel;
  final String actualLabel;

  const _BarGroup({
    required this.previo,
    required this.actual,
    required this.color,
    required this.previoLabel,
    required this.actualLabel,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final maxWidth = constraints.maxWidth * 0.85;
      final maxVal = math.max(previo.abs(), actual.abs());
      const double minWidth = 16;

      // Función para construir una barra individual
      Widget bar(double value, Color c, String label, bool isActual) {
        final scaled = maxVal == 0 ? minWidth : (value.abs() / maxVal) * maxWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 18,
              width: scaled.clamp(minWidth, maxWidth),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                gradient: LinearGradient(
                  colors: isActual
                      ? [c.withOpacity(0.95), c.withOpacity(0.6)]
                      : [Colors.grey.shade300, Colors.grey.shade200],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(previo, Colors.grey, "Mes previo · $previoLabel", false),
          const SizedBox(height: 6),
          bar(actual, color, "Mes actual · $actualLabel", true),
        ],
      );
    });
  }
}

// Chip que muestra la tendencia porcentual
class _TrendChip extends StatelessWidget {
  final double? pct;
  final double delta;
  final Color color;

  const _TrendChip({
    required this.pct,
    required this.delta,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bool sinBase = pct == null;
    final String label =
        sinBase ? "Sin base" : "${delta >= 0 ? "▲" : "▼"}${pct!.abs().toStringAsFixed(1)}%";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: sinBase ? Colors.grey.shade200 : color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: sinBase ? Colors.black54 : color,
        ),
      ),
    );
  }
}