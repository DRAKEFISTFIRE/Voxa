import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/ld_text_field.dart';
import '../widgets/ld_button.dart';

/// LoginScreen — pantalla de inicio de sesión.
///
/// Conceptos Flutter clave aquí:
/// - [GlobalKey<FormState>]: identifica el Form widget y permite llamar
///   .validate(), .save(), .reset() desde el State.
/// - [TextEditingController]: controla y lee el contenido de un TextField.
///   SIEMPRE disponer en dispose().
/// - [FocusNode]: gestiona el foco entre campos (saltar de email a password
///   con el teclado). Opcional pero mejora mucho la UX.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  // GlobalKey para acceder al FormState desde fuera del widget Form
  final _formKey = GlobalKey<FormState>();

  // Controllers para leer los valores de los campos
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  // FocusNodes para saltar de un campo al siguiente con "next" del teclado
  final _emailFocus = FocusNode();
  final _passFocus = FocusNode();

  bool _loading = false;
  String? _errorMessage;

  // Animación de entrada — SingleTicker porque solo tenemos un controller
  late AnimationController _animCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);

    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    // Los FocusNodes también necesitan dispose
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Ocultar el teclado antes de procesar — buena práctica UX
    FocusScope.of(context).unfocus();

    // validate() llama a todos los validators del Form y retorna true/false
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      // TODO: reemplazar con tu llamada real a la API/AuthService
      await Future.delayed(const Duration(milliseconds: 1800));

      // mounted check antes de cualquier uso de context después de await
      if (!mounted) return;

      // Navegar a home eliminando el stack (usuario ya está autenticado)
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
        (route) => false,
      );
    } catch (e) {
      // En producción, parseamos el error del servidor aquí
      if (!mounted) return;
      setState(() => _errorMessage = 'Correo o contraseña incorrectos.');
    } finally {
      // finally siempre se ejecuta — perfecto para quitar el loading
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      // resizeToAvoidBottomInset: true (default) — el Scaffold sube el
      // contenido cuando aparece el teclado. Con SingleChildScrollView
      // el usuario puede hacer scroll para ver los campos tapados.
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          // keyboardDismissBehavior: si el usuario hace scroll hacia abajo,
          // se oculta el teclado. Muy buena UX en formularios largos.
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: SlideTransition(
            position: _slideAnim,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Form(
                key: _formKey,
                // autovalidateMode: valida en tiempo real después del primer
                // intento de submit. Antes, el usuario no ve errores.
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildTopBar(),
                    const SizedBox(height: 48),
                    _buildHeader(),
                    const SizedBox(height: 44),
                    LdTextField(
                      label: 'CORREO',
                      hint: 'tu@email.com',
                      controller: _emailCtrl,
                      focusNode: _emailFocus,
                      icon: Icons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      // textInputAction define el botón de acción del teclado:
                      // .next salta al siguiente campo, .done cierra el teclado
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) {
                        // Cuando el usuario presiona "next", movemos el foco
                        FocusScope.of(context).requestFocus(_passFocus);
                      },
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Campo requerido';
                        }
                        // RegExp básico de email — en producción usa un paquete
                        if (!RegExp(r'^[\w-.]+@[\w-]+\.\w+$').hasMatch(v)) {
                          return 'Email inválido';
                        }
                        return null; // null = válido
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
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) {
                        if (v == null || v.length < 6) {
                          return 'Mínimo 6 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    _buildForgotPassword(),
                    // AnimatedSwitcher hace una transición suave cuando
                    // el error aparece o desaparece — más elegante que
                    // un simple if/else con Visibility.
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _errorMessage != null
                          ? _buildError(_errorMessage!)
                          : const SizedBox(height: 8),
                    ),
                    const SizedBox(height: 8),
                    LdButton(
                      label: 'INICIAR SESIÓN',
                      onPressed: _submit,
                      loading: _loading,
                    ),
                    const SizedBox(height: 28),
                    _buildDivider(),
                    const SizedBox(height: 24),
                    _buildSocialButtons(),
                    const SizedBox(height: 28),
                    _buildRegisterLink(),
                    const SizedBox(height: 32),
                    _buildPhraseCard(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        // GestureDetector vs InkWell vs IconButton:
        // - GestureDetector: sin feedback visual, útil para widgets custom
        // - InkWell: efecto ripple (Material), para áreas rectangulares
        // - IconButton: para iconos simples con padding automático
        GestureDetector(
          onTap: () => Navigator.pop(context),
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
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.amberGlow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'A1 → C2',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.amber,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Willkommen\nzurück.',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.1,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              width: 24,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Bienvenido de vuelta',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                color: AppColors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
        // Eliminamos el padding excesivo del TextButton por defecto
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          '¿Olvidaste tu contraseña?',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 13,
            color: AppColors.amber,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    // key es necesario para que AnimatedSwitcher detecte el cambio de widget
    return Container(
      key: const ValueKey('error'),
      margin: const EdgeInsets.only(bottom: 8, top: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.spaceGrotesk(
                color: AppColors.error,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(height: 1, color: AppColors.border),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'o continúa con',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Container(height: 1, color: AppColors.border),
        ),
      ],
    );
  }

  Widget _buildSocialButtons() {
    return Row(
      children: [
        Expanded(child: _socialBtn('Google', Icons.g_mobiledata_rounded)),
        const SizedBox(width: 12),
        Expanded(child: _socialBtn('Apple', Icons.apple_rounded)),
      ],
    );
  }

  Widget _socialBtn(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        // TODO: implementar OAuth con google_sign_in / sign_in_with_apple
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Próximamente: $label Sign In',
              style: GoogleFonts.spaceGrotesk(),
            ),
            backgroundColor: AppColors.bgElevated,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '¿Nuevo por aquí?  ',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pushReplacementNamed(context, '/register'),
            child: Text(
              'Crear cuenta',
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

  Widget _buildPhraseCard() {
    // Esta tarjeta podría recibir los datos desde un servicio.
    // Por ahora es estática, pero la estructura ya la prepara para ser dinámica.
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.amberGlow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'FRASE DEL DÍA',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppColors.amber,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.auto_awesome_rounded, color: AppColors.amberDim, size: 16),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '"Übung macht den Meister."',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontStyle: FontStyle.italic,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'La práctica hace al maestro.',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}