import 'package:flutter/material.dart';
import '../controllers/finance_controller.dart';
import '../widgets/summary_card.dart';
import '../widgets/movement_item.dart';
import 'form_screen.dart';
import 'analysis_screen.dart';

// Pantalla principal de la aplicación
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  // Instancia del controlador para manejar la lógica de finanzas
  final controller = FinanceController();
  
  // Variable para controlar el estado de carga
  bool _isLoading = false;
  String? _errorMessage;

  // Método asíncrono para obtener datos desde SQLite
  Future<List<Map<String, dynamic>>> cargar() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      
      print("🔄 Cargando movimientos...");
      final movimientos = await controller.obtenerMovimientos();
      print("✅ Movimientos cargados: ${movimientos.length}");
      
      setState(() {
        _isLoading = false;
      });
      
      return movimientos;
    } catch (e) {
      print("❌ Error al cargar movimientos: $e");
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {

    // Colores base para el degradado de fondo
    const backgroundTop = Color(0xFFF6F8FC);
    const backgroundBottom = Color(0xFFE8EEF6);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Finanzas"),
        actions: [
          // Botón para navegar a la pantalla de análisis
          IconButton(
            tooltip: "Ver análisis",
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AnalysisScreen()),
              );
            },
          )
        ],
      ),

      // Fondo con degradado
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [backgroundTop, backgroundBottom],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),

          // FutureBuilder para manejar datos asíncronos
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: cargar(),
            builder: (context, snapshot) {

            // Manejo de error en la carga de datos
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Error al cargar datos",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage ?? snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {}); // Recarga los datos
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text("Reintentar"),
                    ),
                  ],
                ),
              );
            }

            // Mientras carga los datos muestra indicador de progreso
            if (!snapshot.hasData) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text("Cargando movimientos..."),
                  ],
                ),
              );
            }

            // Datos obtenidos de la base de datos
            List<Map<String, dynamic>> data = snapshot.data!;
            
            // Verificar si no hay datos
            if (data.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      size: 80,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "No hay movimientos registrados",
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Presiona el botón + para agregar tu primer movimiento",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              );
            }

            // Cálculos usando el controlador
            double ingresos = controller.totalIngresos(data);
            double gastos = controller.totalGastos(data);
            double saldo = controller.getBalance(data);
            var mayorGasto = controller.getMayorCategoria(data, 'gasto');
            var mayorIngreso = controller.getMayorCategoria(data, 'ingreso');

            return Column(
              children: [

                // Tarjeta resumen (ingresos, gastos, saldo) - navega a análisis al tocarla
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AnalysisScreen(),
                      ),
                    );
                  },
                  child: SummaryCard(
                    ingresos: ingresos,
                    gastos: gastos,
                    saldo: saldo,
                  ),
                ),

                // Panel de análisis rápido con métricas principales
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4)
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Título de la sección de análisis
                      const Row(
                        children: [
                          Icon(Icons.analytics, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            "Análisis",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Muestra la categoría con mayor gasto
                      mayorGasto == null
                          ? const Text("No hay datos suficientes")
                          : Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Mayor gasto: ${mayorGasto['categoria']}",
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text("\$${(mayorGasto['monto'] as num).toStringAsFixed(2)}"),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Muestra la categoría con mayor ingreso
                      mayorIngreso == null
                          ? const Text("Aún sin ingresos registrados")
                          : Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Mayor ingreso: ${mayorIngreso['categoria']}",
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text("\$${(mayorIngreso['monto'] as num).toStringAsFixed(2)}"),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Mensaje de estado según el balance
                      saldo < 0
                          ? const Text(
                              "⚠ Estás gastando más de lo que ganas",
                              style: TextStyle(color: Colors.red),
                            )
                          : const Text(
                              "✔ Buen control financiero",
                              style: TextStyle(color: Colors.green),
                            ),
                    ],
                  ),
                ),

                // Lista de movimientos financieros
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      return MovementItem(
                        item: data[index],
                        onTap: (item) => _showMovementActions(item),
                      );
                    },
                  ),
                ),

                // Botón flotante para agregar nuevo movimiento
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(14),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text("Agregar movimiento"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FormScreen(),
                        ),
                      ).then((_) => setState(() {
                            // Refresca la pantalla al volver del formulario
                          }));
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
  }
  
  // Muestra un modal con opciones para editar o eliminar un movimiento
  Future<void> _showMovementActions(Map item) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Opción para editar movimiento
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("Editar"),
              onTap: () {
                Navigator.pop(context); // Cierra el modal
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        FormScreen(movement: Map<String, dynamic>.from(item)),
                  ),
                ).then((_) => setState(() {})); // Refresca al volver
              },
            ),
            // Opción para eliminar movimiento
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Eliminar"),
              onTap: () async {
                try {
                  // Elimina el movimiento de la base de datos
                  await controller.eliminarMovimiento(item['id'] as int);
                  Navigator.pop(context); // Cierra el modal
                  setState(() {}); // Refresca la pantalla
                  // Muestra mensaje de confirmación
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Movimiento eliminado"),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Error al eliminar: $e"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
