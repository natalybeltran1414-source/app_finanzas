import 'package:flutter/material.dart';
import '../controllers/finance_controller.dart';

// Pantalla de formulario para crear o editar movimientos financieros
class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.movement});

  final Map<String, dynamic>? movement; // null para nuevo, map para editar
  
  @override
  _FormScreenState createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  // Instancia del controlador para acceder a las funciones de base de datos
  final controller = FinanceController();

  // Controladores de inputs para los campos de texto
  final descController = TextEditingController();  // Controlador para descripción
  final montoController = TextEditingController(); // Controlador para monto
  
  // Variables de estado para los dropdowns
  String tipoSeleccionado = "ingreso";      // Tipo de movimiento (ingreso/gasto)
  String categoriaSeleccionada = "Salario"; // Categoría seleccionada
  
  // Variable para mostrar mensajes de error
  String error = "";

  // Listas de categorías predefinidas para ingresos
  final List<String> categoriasIngreso = const [
    "Salario",
    "Venta",
    "Inversión",
    "Regalía",
    "Reembolso",
    "Otro ingreso",
  ];

  // Listas de categorías predefinidas para gastos
  final List<String> categoriasGasto = const [
    "Comida",
    "Vivienda",
    "Transporte",
    "Salud",
    "Educación",
    "Entretenimiento",
    "Impuestos",
    "Deuda",
    "Otro gasto",
  ];

  // Método para validar los campos y guardar el movimiento
  void guardar() async {
    // Obtiene los valores de los campos
    String tipo = tipoSeleccionado;
    String desc = descController.text.trim();
    String montoText = montoController.text.trim();
    String categoria = categoriaSeleccionada;

    // VALIDACIONES: verifica que los campos no estén vacíos
    if (desc.isEmpty || montoText.isEmpty) {
      setState(() => error = "Todos los campos son obligatorios");
      return;
    }

    // Intenta convertir el monto a número decimal
    double? monto = double.tryParse(montoText);

    // Valida que el monto sea un número positivo
    if (monto == null || monto <= 0) {
      setState(() => error = "Monto inválido");
      return;
    }

    // Decide si es una inserción nueva o una actualización
    if (widget.movement == null) {
      // Guardar nuevo movimiento en SQLite
      await controller.insertarMovimiento(
        tipo,
        desc,
        monto,
        categoria,
        fecha: DateTime.now(),
      );
    } else {
      // Actualizar movimiento existente
      await controller.actualizarMovimiento(
        widget.movement!['id'] as int,  // ID del movimiento a editar
        tipo,
        desc,
        monto,
        categoria,
        fecha: DateTime.now(),
      );
    }

    // Regresar a pantalla anterior después de guardar
    Navigator.pop(context);
  }

  @override
  void dispose() {
    // Limpia los controladores para liberar memoria
    descController.dispose();
    montoController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Si se está editando un movimiento existente, carga sus datos
    if (widget.movement != null) {
      // Carga el tipo de movimiento
      tipoSeleccionado = widget.movement!['tipo'] as String? ?? "ingreso";
      
      // Carga la categoría, si no existe asigna la primera según el tipo
      categoriaSeleccionada =
          widget.movement!['categoria'] as String? ??
              (tipoSeleccionado == "ingreso"
                  ? categoriasIngreso.first
                  : categoriasGasto.first);
      
      // Carga la descripción
      descController.text = widget.movement!['descripcion'] ?? '';
      
      // Carga el monto como string
      montoController.text =
          (widget.movement!['monto'] as num?)?.toString() ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Título dinámico según si es nuevo o edición
        title: Text(widget.movement == null
            ? "Nuevo Movimiento"
            : "Editar Movimiento"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Dropdown para seleccionar tipo (Ingreso/Gasto)
                DropdownButtonFormField<String>(
                  value: tipoSeleccionado,
                  items: const [
                    DropdownMenuItem(value: "ingreso", child: Text("Ingreso")),
                    DropdownMenuItem(value: "gasto", child: Text("Gasto")),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        tipoSeleccionado = value;
                        // Reinicia categoría según tipo seleccionado
                        categoriaSeleccionada = value == "ingreso"
                            ? categoriasIngreso.first
                            : categoriasGasto.first;
                      });
                    }
                  },
                  decoration: const InputDecoration(labelText: "Tipo"),
                ),
                const SizedBox(height: 14),
                
                // Dropdown para seleccionar categoría (dinámico según tipo)
                DropdownButtonFormField<String>(
                  value: categoriaSeleccionada,
                  items: (tipoSeleccionado == "ingreso"
                          ? categoriasIngreso
                          : categoriasGasto)
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => categoriaSeleccionada = value);
                    }
                  },
                  decoration: const InputDecoration(labelText: "Categoría"),
                ),
                const SizedBox(height: 14),
                
                // Campo de texto para la descripción
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: "Descripción"),
                  textInputAction: TextInputAction.next, // Pasa al siguiente campo
                ),
                const SizedBox(height: 14),
                
                // Campo de texto para el monto (solo números)
                TextField(
                  controller: montoController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: "Monto"),
                  onSubmitted: (_) => guardar(), // Guarda al presionar Enter
                ),
                const SizedBox(height: 12),
                
                // Muestra mensaje de error si existe
                if (error.isNotEmpty)
                  Text(
                    error,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 6),
                
                // Botón para guardar o actualizar según el contexto
                ElevatedButton.icon(
                  onPressed: guardar,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(widget.movement == null ? "Guardar" : "Actualizar"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}