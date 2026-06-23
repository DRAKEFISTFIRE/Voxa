import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/ld_button.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  late AnimationController _heroCtrl;
  late AnimationController _contentCtrl;
  late Animation<double> _fadeHero;
  late Animation<Offset> _slideContent;
  late Animation<double> _fadeContent;

  // Animated typing effect
  final String _phrase = 'Sprechen Sie Deutsch?';
  String _displayed = '';
  int _charIndex = 0;

  @override
  void initState() {
    super.initState();

    _heroCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _contentCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

    _fadeHero = CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut);
    _slideContent = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));
    _fadeContent = CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut);

    _heroCtrl.forward().then((_) {
      _contentCtrl.forward();
      _startTyping();
    });
  }

  void _startTyping() async {
    await Future.delayed(const Duration(milliseconds: 300));
    while (_charIndex < _phrase.length) {
      await Future.delayed(const Duration(milliseconds: 60));
      if (mounted) {
        setState(() {
          _charIndex++;
          _displayed = _phrase.substring(0, _charIndex);
        });
      }
    }
  }

  @override
  void dispose() {
    _heroCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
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
              const SizedBox(height: 40),

              // Hero section
              FadeTransition(
                opacity: _fadeHero,
                child: _buildHero(),
              ),

              const Spacer(),

              // Content
              SlideTransition(
                position: _slideContent,
                child: FadeTransition(
                  opacity: _fadeContent,
                  child: _buildContent(),
                ),
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      children: [
        // Animated logo mark
        _buildLogoMark(),
        const SizedBox(height: 32),

        // Typing effect
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _displayed,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 20,
                color: AppColors.amber,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            _buildCursor(),
          ],
        ),
        const SizedBox(height: 8),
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

  Widget _buildCursor() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, _) {
        return AnimatedOpacity(
          opacity: _charIndex < _phrase.length ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: 2,
            height: 22,
            margin: const EdgeInsets.only(left: 2),
            color: AppColors.amber,
          ),
        );
      },
    );
  }

  Widget _buildLogoMark() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow ring
        Container(
          width: 130,
          height: 130,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [AppColors.amberGlow, Colors.transparent],
            ),
          ),
        ),
        // Middle ring
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.amberDim, width: 1),
            color: AppColors.bgCard,
          ),
        ),
        // Inner content
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bgElevated,
            border: Border.all(color: AppColors.amber, width: 2),
          ),
          child: Center(
            child: Text(
              'DE',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.amber,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
        // Decorative dots
        ..._buildOrbitDots(),
      ],
    );
  }

  List<Widget> _buildOrbitDots() {
    final positions = [
      const Offset(0, -62),
      const Offset(62, 0),
      const Offset(0, 62),
      const Offset(-62, 0),
    ];
    return positions.map((pos) => Positioned(
      left: 65 + pos.dx - 4,
      top: 65 + pos.dy - 4,
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.amberDim,
        ),
      ),
    )).toList();
  }

  Widget _buildContent() {
    return Column(
      children: [
        Text(
          'Aprende alemán\ncomo un nativo.',
          textAlign: TextAlign.center,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.15,
            letterSpacing: -1.0,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Lecciones adaptadas a tu ritmo.\nSin mascotas. Sin ruido. Solo alemán.',
          textAlign: TextAlign.center,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 15,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 40),

        // Level selector pills
        _buildLevelRow(),
        const SizedBox(height: 36),

        LdButton(
          label: 'EMPEZAR AHORA',
          onPressed: () => Navigator.pushNamed(context, '/register'),
        ),
        const SizedBox(height: 14),
        LdButton(
          label: 'Ya tengo cuenta',
          secondary: true,
          onPressed: () => Navigator.pushNamed(context, '/login'),
        ),
      ],
    );
  }

  Widget _buildLevelRow() {
    final levels = ['A1', 'A2', 'B1', 'B2', 'C1'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: levels.asMap().entries.map((e) {
        final isActive = e.key == 0;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? AppColors.amber : AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? AppColors.amber : AppColors.border,
              width: 1,
            ),
          ),
          child: Text(
            e.value,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 12,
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
