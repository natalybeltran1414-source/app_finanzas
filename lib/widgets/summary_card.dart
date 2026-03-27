import 'package:flutter/material.dart';

// Widget reutilizable para mostrar resumen financiero (Responsivo)
// Muestra las métricas principales: saldo, ingresos y gastos
class SummaryCard extends StatelessWidget {
  final double ingresos;  // Total de ingresos
  final double gastos;    // Total de gastos
  final double saldo;     // Balance (ingresos - gastos)

  const SummaryCard({
    super.key,
    required this.ingresos,
    required this.gastos,
    required this.saldo,
  });

  @override
  Widget build(BuildContext context) {
    // Color dinámico para saldo: verde si es positivo, rojo si es negativo
    final Color saldoColor =
        saldo >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626);

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 16, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16), // Padding ajustado para pantallas pequeñas
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título de la tarjeta
            Text(
              "Resumen",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
            ),

            const SizedBox(height: 12),

            // Fila de métricas (usa Expanded para repartir el ancho equitativamente)
            Row(
              children: [
                _Metric(
                  label: "Saldo",
                  value: saldo,
                  color: saldoColor,
                  icon: Icons.account_balance_wallet_outlined,
                ),
                const SizedBox(width: 8), // Espaciado pequeño entre tarjetas
                _Metric(
                  label: "Ingresos",
                  value: ingresos,
                  color: const Color(0xFF16A34A),
                  icon: Icons.arrow_downward_rounded,
                ),
                const SizedBox(width: 8),
                _Metric(
                  label: "Gastos",
                  value: gastos,
                  color: const Color(0xFFDC2626),
                  icon: Icons.arrow_upward_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Widget interno para cada métrica con protección contra desbordamiento
// Muestra una tarjeta individual con icono, etiqueta y valor
class _Metric extends StatelessWidget {
  final String label;   // Nombre de la métrica (Saldo, Ingresos, Gastos)
  final double value;   // Valor numérico de la métrica
  final Color color;    // Color asociado a la métrica
  final IconData icon;   // Icono representativo

  const _Metric({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fila con icono y label (Flexible para que el texto no empuje al icono)
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis, // Pone "..." si el nombre es muy largo
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.black87,
                          fontWeight: FontWeight.w700,
                          fontSize: 10, // Tamaño de fuente optimizado para móviles
                        ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Valor con formato de moneda (FittedBox escala el texto hacia abajo si no cabe)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                "\$${value.toStringAsFixed(2)}",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}