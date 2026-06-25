import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/ld_text_field.dart';
import '../widgets/ld_button.dart';

/// RegisterScreen — registro en 2 pasos.
///
/// Patrón importante: formularios multi-paso.
/// En vez de múltiples routes, usamos un int [_step] para mostrar
/// distintos widgets dentro del mismo Scaffold. La animación de
/// transición entre pasos se hace manualmente con un AnimationController.
///
/// Por qué no usar un PageView o Navigator anidado:
/// - Mantiene el mismo Scaffold (no hay double SafeArea)
/// - El progress bar está en el mismo nivel que los pasos
/// - Navegación hacia atrás con el botón nativo funciona limpio
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passFocus = FocusNode();

  bool _loading = false;
  int _step = 0;
  int _selectedLevel = 0;

  late AnimationController _pageCtrl;
  late Animation<Offset> _slideIn;
  late Animation<double> _fadeAnim;

  // Los datos del nivel como lista de Maps.
  // En producción esto vendría de un modelo de datos (Level class).
  // Por ahora Maps son suficientes para la UI.
  static const _levels = [
    {
      'code': 'A1',
      'title': 'Anfänger',
      'subtitle': 'Soy un completo principiante',
      'emoji': '🌱',
    },
    {
      'code': 'A2',
      'title': 'Grundkenntnisse',
      'subtitle': 'Conozco algunas palabras',
      'emoji': '📖',
    },
    {
      'code': 'B1',
      'title': 'Mittelstufe',
      'subtitle': 'Mantengo conversaciones simples',
      'emoji': '💬',
    },
    {
      'code': 'B2',
      'title': 'Oberstufe',
      'subtitle': 'Me defiendo con fluidez',
      'emoji': '🎯',
    },
    {
      'code': 'C1',
      'title': 'Fortgeschritten',
      'subtitle': 'Quiero perfeccionar mi alemán',
      'emoji': '🔥',
    },
  ];

  @override
  void initState() {
    super.initState();

    _pageCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    // Slide desde la derecha para el paso siguiente,
    // desde la izquierda cuando se retrocede.
    // Aquí lo simplificamos con siempre desde la derecha.
    _slideIn = Tween<Offset>(
      begin: const Offset(0.04, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut));

    _fadeAnim = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut);

    _pageCtrl.forward();

    // Escuchar cambios en el campo de contraseña para actualizar
    // el indicador de fortaleza en tiempo real
    _passCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  /// Avanzar al paso siguiente con validación previa.
  void _nextStep() {
    FocusScope.of(context).unfocus();

    // Validar solo en el paso 0 (el form solo existe ahí)
    if (_step == 0 && !_formKey.currentState!.validate()) return;

    setState(() => _step = 1);
    // reset() regresa el controller a 0, luego forward() lo anima a 1
    _pageCtrl
      ..reset()
      ..forward();
  }

  /// Retroceder al paso anterior.
  void _prevStep() {
    setState(() => _step = 0);
    _pageCtrl
      ..reset()
      ..forward();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);

    try {
      // TODO: llamar al AuthService.register() con los datos del formulario
      // final levelCode = _levels[_selectedLevel]['code'];
      // await AuthService.register(
      //   name: _nameCtrl.text.trim(),
      //   email: _emailCtrl.text.trim(),
      //   password: _passCtrl.text,
      //   level: levelCode,
      // );

      await Future.delayed(const Duration(milliseconds: 2000)); // Simulación

      if (!mounted) return;

      // Mostrar feedback y navegar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡Cuenta creada! Viel Erfolg! 🎉',
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.bgElevated,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      // WillPopScope intercepta el botón físico de atrás de Android.
      // En Flutter 3.12+ se recomienda PopScope en vez de WillPopScope.
      body: PopScope(
        canPop: _step == 0, // Solo permite pop directo desde el paso 0
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _step == 1) {
            _prevStep(); // Si está en paso 1, retrocede al paso 0
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const SizedBox(height: 24),
                _buildTopBar(),
                const SizedBox(height: 20),
                _buildProgressBar(),
                const SizedBox(height: 36),
                // Expanded ocupa el espacio restante.
                // El contenido interior puede hacer scroll si es largo.
                Expanded(
                  child: SlideTransition(
                    position: _slideIn,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: _step == 0 ? _buildStep0() : _buildStep1(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            if (_step == 1) {
              _prevStep();
            } else {
              Navigator.pop(context);
            }
          },
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          _step == 0 ? 'Crear cuenta' : 'Tu nivel',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        Text(
          '${_step + 1} / 2',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 13,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    // AnimatedContainer re-anima automáticamente cuando cambia widthFactor.
    // Es la opción más simple para animaciones de estado directo.
    return Container(
      height: 3,
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: _step == 0 ? 0.5 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: AppColors.amber,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  // ────────────────────────── PASO 0: DATOS ──────────────────────────

  Widget _buildStep0() {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dein Name.\nDein Weg.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                height: 1.1,
                letterSpacing: -1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tu nombre. Tu camino.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                color: AppColors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 40),
            LdTextField(
              label: 'NOMBRE',
              hint: 'Max Mustermann',
              controller: _nameCtrl,
              focusNode: _nameFocus,
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(_emailFocus),
              validator: (v) {
                if (v == null || v.trim().length < 2) {
                  return 'El nombre es demasiado corto';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            LdTextField(
              label: 'CORREO',
              hint: 'max@muster.de',
              controller: _emailCtrl,
              focusNode: _emailFocus,
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(_passFocus),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Campo requerido';
                if (!RegExp(r'^[\w-.]+@[\w-]+\.\w+$').hasMatch(v.trim())) {
                  return 'Email inválido';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            LdTextField(
              label: 'CONTRASEÑA',
              hint: '••••••••',
              controller: _passCtrl,
              focusNode: _passFocus,
              icon: Icons.lock_outline_rounded,
              obscure: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _nextStep(),
              validator: (v) {
                if (v == null || v.length < 6) return 'Mínimo 6 caracteres';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildPasswordStrength(),
            const SizedBox(height: 32),
            LdButton(label: 'SIGUIENTE', onPressed: _nextStep),
            const SizedBox(height: 22),
            _buildLoginLink(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// Indicador de fortaleza de contraseña.
  /// ValueListenableBuilder es la forma idiomática de escuchar un controller.
  /// Es más eficiente que setState porque solo reconstruye este subtree.
  Widget _buildPasswordStrength() {
    // En initState añadimos addListener(() => setState((){})) para
    // actualizar el widget padre cuando cambia _passCtrl.
    // Alternativamente, aquí usamos el valor actual directamente.
    final pass = _passCtrl.text;
    if (pass.isEmpty) return const SizedBox.shrink();

    final strength = pass.length < 6 ? 1 : pass.length < 10 ? 2 : 3;
    const labels = ['', 'Débil', 'Media', 'Fuerte'];
    const colors = [Colors.transparent, AppColors.error, Colors.orange, AppColors.success];

    return Row(
      children: [
        ...List.generate(3, (i) {
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(right: 6),
              height: 3,
              decoration: BoxDecoration(
                color: i < strength ? colors[strength] : AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
        const SizedBox(width: 10),
        Text(
          labels[strength],
          style: GoogleFonts.spaceGrotesk(
            fontSize: 12,
            color: colors[strength],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ────────────────────────── PASO 1: NIVEL ──────────────────────────

  Widget _buildStep1() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '¿Cuál es tu\nnivel actual?',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Adaptamos el programa completamente a ti.',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 28),
          // Generamos las tarjetas de nivel dinámicamente
          ...List.generate(
            _levels.length,
            (i) => _buildLevelCard(i),
          ),
          const SizedBox(height: 32),
          LdButton(
            label: 'CREAR CUENTA',
            onPressed: _submit,
            loading: _loading,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildLevelCard(int index) {
    final level = _levels[index];
    final isSelected = _selectedLevel == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedLevel = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // Cambia de color según selección — AnimatedContainer interpola
          color: isSelected ? AppColors.amberGlow : AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.amber : AppColors.border,
            // Ancho de borde diferente: da feedback visual claro
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            // Badge del código de nivel
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.amber.withOpacity(0.15)
                    : AppColors.bgElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  level['code']!,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? AppColors.amber : AppColors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    level['title']!,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    level['subtitle']!,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(level['emoji']!, style: const TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '¿Ya tienes cuenta?  ',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pushReplacementNamed(context, '/login'),
            child: Text(
              'Iniciar sesión',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.amber,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.amber,
              ),
            ),
          ),
        ],
      ),
    );
  }
}