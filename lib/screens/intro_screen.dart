import 'package:flutter/material.dart';

// Pantalla de introducción que se muestra al iniciar la aplicación
// StatefulWidget obligatorio para manejar estado si es necesario
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onEntrar});

  final VoidCallback onEntrar; // Callback para navegar a la pantalla principal

  @override
  _IntroScreenState createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  @override
  Widget build(BuildContext context) {
    // Obtiene el tamaño de la pantalla para dimensiones responsivas
    final size = MediaQuery.of(context).size;
    // Calcula el tamaño del ícono basado en el ancho de la pantalla con límites seguros
    final iconSize = (size.width * 0.22).clamp(72, 180);

    // Colores principales del gradiente
    const primary = Color(0xFF2563EB);
    const secondary = Color(0xFF60A5FA);

    return Scaffold(
      body: Container(
        // Aplica un gradiente de fondo de color azul
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [primary, secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      // Imagen principal con efecto de círculo
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15), // Fondo semitransparente
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white30), // Borde sutil
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/icon/finanzas.png', // Imagen del icono
                            width: iconSize.toDouble(),
                            height: iconSize.toDouble(),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Título principal de la aplicación
                      Text(
                        "Finanzas",
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Descripción de la funcionalidad de la app
                      Text(
                        "Controla ingresos y gastos con una vista clara y simple.",
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Botón para ingresar a la aplicación principal
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white, // Fondo blanco
                          foregroundColor: primary, // Texto en color primario
                          padding: const EdgeInsets.symmetric(
                              horizontal: 42, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18), // Bordes redondeados
                          ),
                        ),

                        // Ejecuta el callback proporcionado por el padre
                        onPressed: widget.onEntrar,

                        child: const Text("Entrar"),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
