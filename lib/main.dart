import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/intro_screen.dart';
import 'screens/home_screen.dart';

// Punto de entrada de la aplicación
void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Necesario para inicializar SQLite
  runApp(const MyApp());
}

// Widget raíz de la aplicación
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    // Colores base para el tema de la aplicación
    const primary = Color(0xFF2563EB);
    const secondary = Color(0xFF60A5FA);
    const background = Color(0xFFF4F7FB);

    // Tema base de Material 3
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        surface: Colors.white,
        background: background,
      ),
      scaffoldBackgroundColor: background,
      useMaterial3: true,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Finanzas',

      // Tema personalizado de la aplicación
      theme: base.copyWith(
        // Usa la fuente Poppins para todo el texto
        textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),

        // Estilo de la AppBar
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: primary,
          elevation: 1,
        ),

        // Estilo de los botones elevados
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),

        // Estilo de los campos de texto
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.black12),
          ),
          labelStyle: TextStyle(color: Colors.grey.shade700),
          hintStyle: const TextStyle(color: Colors.black45),
        ),

        // Estilo de las tarjetas
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.black12),
          ),
        ),
      ),

      // Widget principal que maneja la navegación inicial
      home: const MainPage(), // Usa PageView para transición entre intro y home
    );
  }
}

// Widget que maneja el PageView para la navegación inicial
// Permite una transición suave entre la pantalla de introducción y la pantalla principal
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // Controlador para manejar las páginas del PageView
  final PageController _controller = PageController();

  @override
  void dispose() {
    // Limpia el controlador cuando el widget se destruye
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _controller,
      physics: const NeverScrollableScrollPhysics(), // Evita deslizamiento manual, solo navegación programática
      children: [

        // Primera página: Pantalla de introducción
        IntroScreen(
          onEntrar: () {
            // Cuando se presiona "Entrar", navega a la página principal
            _controller.animateToPage(
              1,
              duration: const Duration(milliseconds: 500),
              curve: Curves.ease,
            );
          },
        ),

        // Segunda página: Pantalla principal de la aplicación
        const HomeScreen(),
      ],
    );
  }
}