import 'package:flutter/material.dart';

// Widget que representa cada movimiento en la lista
// Muestra la información de un movimiento financiero (ingreso o gasto)
class MovementItem extends StatelessWidget {
  final Map item;           // Datos del movimiento (tipo, descripción, monto, etc.)
  final void Function(Map item)? onTap;  // Callback cuando se toca el item

  const MovementItem({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    // Determina si el movimiento es un ingreso o un gasto
    final bool esIngreso = item['tipo'] == 'ingreso';
    
    // Obtiene la categoría, si no existe o está vacía usa 'General' como valor por defecto
    final String categoria =
        (item['categoria'] as String?)?.isNotEmpty == true
            ? item['categoria']
            : 'General';
    
    // Obtiene la fecha del movimiento
    final String fecha = (item['fecha'] as String?) ?? '';

    // Color según el tipo (verde para ingresos, naranja para gastos)
    final Color color =
        esIngreso ? const Color(0xFF2DB178) : const Color(0xFFE76F51);

    // Obtiene el monto como double, asegurando que sea un número válido
    final double monto = (item['monto'] as num?)?.toDouble() ?? 0;

    return GestureDetector(
      onTap: () {
        // Ejecuta el callback si existe cuando se toca el item
        if (onTap != null) {
          onTap!(item);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Container(
          // Estilo de la tarjeta que contiene el movimiento
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.black12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: ListTile(
            // Círculo con ícono que indica el tipo de movimiento
            leading: CircleAvatar(
              backgroundColor: color.withOpacity(0.16),
              child: Icon(
                esIngreso
                    ? Icons.trending_down_rounded  // Ícono para ingreso
                    : Icons.trending_up_rounded,  // Ícono para gasto
                color: color,
              ),
            ),
            // Descripción del movimiento (título)
            title: Text(
              item['descripcion'] ?? '',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
            // Subtítulo con tipo, categoría y fecha (solo muestra la fecha sin hora)
            subtitle: Text(
              "${esIngreso ? "Ingreso" : "Gasto"} · $categoria${fecha.isNotEmpty ? " · ${fecha.split('T').first}" : ""}",
              style: TextStyle(color: Colors.grey.shade600),
            ),
            // Monto del movimiento formateado como moneda
            trailing: Text(
              "\$${monto.toStringAsFixed(2)}",
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}