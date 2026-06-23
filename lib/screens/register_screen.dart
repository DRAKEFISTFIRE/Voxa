import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/ld_text_field.dart';
import '../widgets/ld_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  int _step = 0; // 0 = datos, 1 = nivel
  int _selectedLevel = 0;

  late AnimationController _pageCtrl;
  late Animation<Offset> _slideIn;
  late Animation<double> _fadeAnim;

  final _levels = [
    {'code': 'A1', 'title': 'Anfänger', 'subtitle': 'Soy un completo principiante', 'emoji': '🌱'},
    {'code': 'A2', 'title': 'Grundkenntnisse', 'subtitle': 'Conozco algunas palabras', 'emoji': '📖'},
    {'code': 'B1', 'title': 'Mittelstufe', 'subtitle': 'Puedo mantener conversaciones simples', 'emoji': '💬'},
    {'code': 'B2', 'title': 'Oberstufe', 'subtitle': 'Me defiendo con fluidez', 'emoji': '🎯'},
    {'code': 'C1', 'title': 'Fortgeschritten', 'subtitle': 'Quiero perfeccionar mi alemán', 'emoji': '🔥'},
  ];

  @override
  void initState() {
    super.initState();
    _pageCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _slideIn = Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut);
    _pageCtrl.forward();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step == 0 && !_formKey.currentState!.validate()) return;
    setState(() => _step = 1);
    _pageCtrl.reset();
    _pageCtrl.forward();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡Cuenta creada! Viel Erfolg! 🎉',
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.bgElevated,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 24),
              _buildTopBar(context),
              const SizedBox(height: 24),
              _buildProgressBar(),
              const SizedBox(height: 40),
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
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            if (_step == 1) {
              setState(() => _step = 0);
              _pageCtrl.reset();
              _pageCtrl.forward();
            } else {
              Navigator.pop(context);
            }
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary, size: 20),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          _step == 0 ? 'Crear cuenta' : 'Tu nivel',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        Text(
          '${_step + 1}/2',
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
            boxShadow: [BoxShadow(color: AppColors.amberGlow, blurRadius: 8)],
          ),
        ),
      ),
    );
  }

  Widget _buildStep0() {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dein Name.\nDein Weg.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                height: 1.1,
                letterSpacing: -1.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Tu nombre. Tu camino.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                color: AppColors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 44),
            LdTextField(
              label: 'NOMBRE',
              hint: 'Max Mustermann',
              controller: _nameCtrl,
              icon: Icons.person_outline_rounded,
              validator: (v) => (v == null || v.length < 2) ? 'Nombre demasiado corto' : null,
            ),
            const SizedBox(height: 24),
            LdTextField(
              label: 'CORREO',
              hint: 'max@muster.de',
              controller: _emailCtrl,
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Campo requerido';
                if (!v.contains('@')) return 'Email inválido';
                return null;
              },
            ),
            const SizedBox(height: 24),
            LdTextField(
              label: 'CONTRASEÑA',
              hint: '••••••••',
              controller: _passCtrl,
              icon: Icons.lock_outline_rounded,
              obscure: true,
              validator: (v) => (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null,
            ),
            const SizedBox(height: 16),
            _buildPasswordStrength(),
            const SizedBox(height: 36),
            LdButton(label: 'SIGUIENTE', onPressed: _nextStep),
            const SizedBox(height: 24),
            _buildLoginLink(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordStrength() {
    final pass = _passCtrl.text;
    final strength = pass.isEmpty
        ? 0
        : pass.length < 6
            ? 1
            : pass.length < 10
                ? 2
                : 3;
    final labels = ['', 'Débil', 'Media', 'Fuerte'];
    final colors = [Colors.transparent, AppColors.error, Colors.orange, AppColors.success];

    return ValueListenableBuilder(
      valueListenable: _passCtrl,
      builder: (context, value, _) {
        final pass = _passCtrl.text;
        final s = pass.isEmpty ? 0 : pass.length < 6 ? 1 : pass.length < 10 ? 2 : 3;
        if (s == 0) return const SizedBox.shrink();
        return Row(
          children: [
            ...List.generate(3, (i) => Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(right: 6),
                height: 3,
                decoration: BoxDecoration(
                  color: i < s ? colors[s] : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            )),
            const SizedBox(width: 10),
            Text(
              labels[s],
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                color: colors[s],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '¿Cuál es tu\nnivel actual?',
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
            'Adaptamos el programa a ti.',
            style: GoogleFonts.spaceGrotesk(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: 32),
          ...List.generate(_levels.length, (i) => _buildLevelCard(i)),
          const SizedBox(height: 36),
          LdButton(label: 'CREAR CUENTA', onPressed: _submit, loading: _loading),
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
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.amberGlow : AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.amber : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: AppColors.amberGlow, blurRadius: 12)]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.amber.withOpacity(0.15) : AppColors.bgElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(level['code']!, style: GoogleFonts.spaceGrotesk(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? AppColors.amber : AppColors.textMuted,
                )),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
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
            Text(level['emoji']!, style: const TextStyle(fontSize: 22)),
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
          Text('¿Ya tienes cuenta? ', style: GoogleFonts.spaceGrotesk(fontSize: 14, color: AppColors.textSecondary)),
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
