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

  // Método asíncrono para obtener datos desde SQLite
  Future<List<Map<String, dynamic>>> cargar() async {
    return await controller.obtenerMovimientos();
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
      body: Container(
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

            // Mientras carga los datos muestra indicador de progreso
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Datos obtenidos de la base de datos
            List<Map<String, dynamic>> data = snapshot.data!;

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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Mayor gasto: ${mayorGasto['categoria']}"),
                                Text("\$${mayorGasto['monto']}"),
                              ],
                            ),

                      const SizedBox(height: 6),

                      // Muestra la categoría con mayor ingreso
                      mayorIngreso == null
                          ? const Text("Aún sin ingresos registrados")
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Mayor ingreso: ${mayorIngreso['categoria']}"),
                                Text("\$${mayorIngreso['monto']}"),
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
                  child: data.isEmpty
                      ? const Center(
                          child: Text("No hay movimientos"),
                        )
                      : ListView.builder(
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
                // Elimina el movimiento de la base de datos
                await controller.eliminarMovimiento(item['id'] as int);
                Navigator.pop(context); // Cierra el modal
                setState(() {}); // Refresca la pantalla
                // Muestra mensaje de confirmación
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Movimiento eliminado")),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}