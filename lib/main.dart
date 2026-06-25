import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'package:flutter/cupertino.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Fijar la orientación a portrait (vertical).
  // En apps de aprendizaje tipo Duolingo, solo orientación vertical.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configurar el estilo de la status bar (barra superior del móvil).
  // Brightness.dark = iconos blancos → sobre fondo oscuro.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.bgPrimary,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const LinguaDarkApp());
}

class LinguaDarkApp extends StatelessWidget {
  const LinguaDarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LinguaDark',
      debugShowCheckedModeBanner: false,

      // Tema global: evita tener que definir colores en cada widget.
      // Los widgets de Material (AppBar, Dialog, etc.) heredan de aquí.
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bgPrimary,
        colorScheme: ColorScheme.dark(
          primary: AppColors.amber,
          secondary: AppColors.amber,
          surface: AppColors.bgCard,
          error: AppColors.error,
        ),
        // textTheme global: aplica SpaceGrotesk a todos los Text widgets
        // que no especifiquen su propio estilo.
        textTheme: GoogleFonts.spaceGroteskTextTheme(
          ThemeData.dark().textTheme,
        ).apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
        // Quitar el splash azul de Material en los taps
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        // SnackBar theme global
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.bgElevated,
          contentTextStyle: GoogleFonts.spaceGrotesk(
            color: AppColors.textPrimary,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          },
        ),

      ),

      // Ruta inicial
      initialRoute: '/welcome',

      // Named routes — para proyectos medianos, este approach es limpio.
      // Para proyectos grandes, considera el paquete [go_router].
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
      },

      // onUnknownRoute: fallback para rutas no definidas
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (context) => const WelcomeScreen(),
      ),
    );
  }
}