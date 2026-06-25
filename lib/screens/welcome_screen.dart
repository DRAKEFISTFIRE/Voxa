import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/ld_button.dart';

/// WelcomeScreen — pantalla de bienvenida de LinguaDark.
///
/// Patrones Flutter que debes entender aquí:
/// - [StatefulWidget] + [State] separados: el widget en sí es inmutable,
///   el State contiene los datos mutables y los controllers.
/// - [TickerProviderStateMixin] es necesario cuando tienes múltiples
///   AnimationControllers. Para uno solo usa [SingleTickerProviderStateMixin].
/// - [initState] → [build] → [dispose] es el ciclo de vida. SIEMPRE
///   dispón los controllers en dispose(), o tendrás memory leaks.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  // --- Controllers de animación ---
  // Un AnimationController controla el "tiempo" (0.0 → 1.0).
  // Necesitas [vsync: this] para que se sincronice con el frame rate.
  late AnimationController _heroCtrl;
  late AnimationController _contentCtrl;
  late AnimationController _cursorCtrl; // Para el cursor parpadeante

  // --- Animations derivadas ---
  // Una Animation<T> transforma ese valor 0→1 en un T concreto.
  late Animation<double> _fadeHero;
  late Animation<Offset> _slideContent;
  late Animation<double> _fadeContent;

  // --- Estado del typing effect ---
  final String _phrase = 'Sprechen Sie Deutsch?';
  String _displayed = '';
  int _charIndex = 0;
  bool _typingDone = false;

  @override
  void initState() {
    super.initState();

    // CurvedAnimation aplica una curva de aceleración sobre el controller.
    // El controller va 0→1 lineal; la curva lo deforma.
    _heroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _contentCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _cursorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true); // repeat(reverse: true) = ping-pong

    _fadeHero = CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut);

    // Tween define el rango: desde Offset(0, 0.08) hasta Offset.zero.
    // .animate() lo enlaza al controller.
    _slideContent = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));

    _fadeContent = CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut);

    // Secuencia: primero el hero, luego el content + typing.
    // .then() en un Future retorna un nuevo Future — útil para encadenar.
    _heroCtrl.forward().then((_) {
      _contentCtrl.forward();
      _startTyping();
    });
  }

  /// El typing effect manual es más flexible que un paquete externo.
  /// Usamos async/await para pausar entre caracteres sin bloquear el UI.
  void _startTyping() async {
    await Future.delayed(const Duration(milliseconds: 200));
    while (_charIndex < _phrase.length) {
      await Future.delayed(const Duration(milliseconds: 55));
      // [mounted] es crítico: comprueba que el widget sigue en el árbol.
      // Si el usuario navegó antes de que acabe el loop, mounted = false
      // y no llamamos setState (evitamos el error clásico).
      if (!mounted) return;
      setState(() {
        _charIndex++;
        _displayed = _phrase.substring(0, _charIndex);
      });
    }
    if (mounted) setState(() => _typingDone = true);
  }

  @override
  void dispose() {
    // SIEMPRE disponer en el mismo orden que se crearon.
    _heroCtrl.dispose();
    _contentCtrl.dispose();
    _cursorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      // Stack permite capas superpuestas: el background decoration va primero.
      body: Stack(
        children: [
          _buildBackgroundDecoration(),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    FadeTransition(
                      opacity: _fadeHero,
                      child: _buildHero(),
                    ),
                    const SizedBox(height: 48),
                    SlideTransition(
                      position: _slideContent,
                      child: FadeTransition(
                        opacity: _fadeContent,
                        child: _buildContent(),
                      ),
                    ),
                    const SizedBox(height: 52),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Decoration de fondo: círculos de "glow" posicionados absolutamente.
  /// CustomPaint sería más eficiente para esto, pero este enfoque es más legible.
  Widget _buildBackgroundDecoration() {
    return Positioned.fill(
      child: IgnorePointer( // IgnorePointer hace que los taps lo atraviesen
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -80,
              child: _glowCircle(200, AppColors.amber.withOpacity(0.04)),
            ),
            Positioned(
              bottom: 100,
              left: -100,
              child: _glowCircle(260, AppColors.amber.withOpacity(0.03)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glowCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      children: [
        // Branding minimalista
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.amber,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'LINGUADARK',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.amber,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.amber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),

        // Logo mark
        _buildLogoMark(),
        const SizedBox(height: 36),

        // Typing effect row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _displayed,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 19,
                color: AppColors.amber,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            // FadeTransition con el cursor parpadeante.
            // AnimationController.repeat(reverse:true) hace 0→1→0→1...
            FadeTransition(
              opacity: _typingDone
                  ? const AlwaysStoppedAnimation(0.0) // ocultar al terminar
                  : _cursorCtrl,
              child: Container(
                width: 2,
                height: 20,
                margin: const EdgeInsets.only(left: 2),
                color: AppColors.amber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '¿Hablas alemán?',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 13,
            color: AppColors.textMuted,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildLogoMark() {
    return SizedBox(
      width: 120,
      height: 120,
      // Stack con alignment: todos los hijos se centran por defecto.
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Anillo exterior decorativo
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.amber.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),
          // Anillo medio
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.amberDim, width: 1),
              color: AppColors.bgCard,
            ),
          ),
          // Círculo principal con el texto
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgElevated,
              border: Border.all(color: AppColors.amber, width: 2),
            ),
            child: Center(
              child: Text(
                'DE',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.amber,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          // Puntos cardinales: los generamos con un loop
          ..._buildOrbitDots(),
        ],
      ),
    );
  }

  /// Construye 4 puntos alrededor del logo.
  /// Retornar List<Widget> desde un método helper es patrón común en Flutter
  /// cuando el Spread operator (...) en build() queda muy largo.
  List<Widget> _buildOrbitDots() {
    // Posiciones relativas al centro (60, 60) del Stack de 120x120
    const offsets = [
      Offset(0, -58),
      Offset(58, 0),
      Offset(0, 58),
      Offset(-58, 0),
    ];
    const center = 60.0;
    const dotSize = 7.0;

    return offsets
        .map(
          (pos) => Positioned(
            left: center + pos.dx - dotSize / 2,
            top: center + pos.dy - dotSize / 2,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.amberDim,
              ),
            ),
          ),
        )
        .toList();
  }

  Widget _buildContent() {
    return Column(
      children: [
        // Headline principal
        Text(
          'Aprende alemán\ncomo un nativo.',
          textAlign: TextAlign.center,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 33,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.15,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Lecciones adaptadas a tu ritmo.\nSin mascotas. Sin ruido. Solo alemán.',
          textAlign: TextAlign.center,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 32),

        // Pills de nivel — decorativas, muestran el rango
        _buildLevelRow(),
        const SizedBox(height: 32),

        LdButton(
          label: 'EMPEZAR AHORA',
          onPressed: () => Navigator.pushNamed(context, '/register'),
        ),
        const SizedBox(height: 12),
        LdButton(
          label: 'Ya tengo cuenta',
          secondary: true,
          onPressed: () => Navigator.pushNamed(context, '/login'),
        ),
        const SizedBox(height: 16),

        // Opción de invitado — TextButton nativo de Flutter
        // En vez de crear un widget custom para esto, GestureDetector
        // sobre un Text basta para interacciones simples de texto.
        GestureDetector(
          onTap: _enterAsGuest,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Entrar como invitado',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.textMuted,
                size: 14,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// El guest mode navega directamente a la home sin registro.
  /// La home detectará que no hay token y mostrará funcionalidad limitada.
  void _enterAsGuest() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false, // Limpia el stack de navegación
      arguments: {'isGuest': true},
    );
  }

  Widget _buildLevelRow() {
    const levels = ['A1', 'A2', 'B1', 'B2', 'C1'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: levels.asMap().entries.map((entry) {
        final isActive = entry.key == 0;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: isActive ? AppColors.amber : AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? AppColors.amber : AppColors.border,
            ),
          ),
          child: Text(
            entry.value,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isActive ? AppColors.bgPrimary : AppColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
        );
      }).toList(),
    );
  }
}