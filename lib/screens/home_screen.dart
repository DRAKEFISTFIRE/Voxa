import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// HomeScreen — dashboard principal de LinguaDark.
///
/// Conceptos nuevos aquí:
/// - Recibir argumentos de la ruta anterior (isGuest)
/// - BottomNavigationBar con IndexedStack
/// - CustomScrollView + SliverList para listas performantes
/// - Separación de datos en listas de modelos simples
///
/// Por qué [IndexedStack] para el bottom nav:
/// Mantiene el estado de cada tab vivo (no los destruye al cambiar de tab).
/// Alternativa: Navigator por tab (más complejo, más potente).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentTab = 0;
  bool _isGuest = false;

  // Animación de entrada general
  late AnimationController _enterCtrl;
  late Animation<double> _enterFade;
  late Animation<Offset> _enterSlide;

  // Datos de las lecciones — en producción vendrían de un repositorio/API
  final _lessons = [
    {
      'title': 'Saludos básicos',
      'subtitle': 'Lektion 1 · A1',
      'emoji': '🗣',
      'locked': false,
      'completed': false,
      'active': true,
    },
    {
      'title': 'Números 1–20',
      'subtitle': 'Lektion 2 · A1',
      'emoji': '🔢',
      'locked': true,
      'completed': false,
      'active': false,
    },
    {
      'title': 'Pronunciación',
      'subtitle': 'Lektion 3 · A1',
      'emoji': '🎵',
      'locked': true,
      'completed': false,
      'active': false,
    },
    {
      'title': 'Colores y formas',
      'subtitle': 'Lektion 4 · A1',
      'emoji': '🎨',
      'locked': true,
      'completed': false,
      'active': false,
    },
  ];

  // Frases de motivación que rotan
  final _motivations = [
    'Jeder Tag ist eine neue Chance.',
    'Schritt für Schritt zum Ziel.',
    'Du schaffst das!',
  ];

  @override
  void initState() {
    super.initState();

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _enterFade = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
    _enterSlide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut));

    _enterCtrl.forward();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // didChangeDependencies es donde podemos leer los arguments de la ruta.
    // Alternativamente, los leemos en build() una vez con ModalRoute.
    // Se hace aquí para que _isGuest esté disponible desde el primer frame.
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _isGuest = args?['isGuest'] == true;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      // IndexedStack mantiene todos los tabs vivos simultáneamente.
      // Solo el tab activo es visible, pero todos conservan su estado.
      body: IndexedStack(
        index: _currentTab,
        children: [
          _buildHomeTab(),
          _buildPlaceholderTab('Lecciones', Icons.book_outlined),
          _buildPlaceholderTab('Práctica', Icons.sports_martial_arts_rounded),
          _buildPlaceholderTab('Logros', Icons.star_outline_rounded),
          _buildPlaceholderTab('Perfil', Icons.person_outline_rounded),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ──────────────────────── HOME TAB ────────────────────────

  Widget _buildHomeTab() {
    return FadeTransition(
      opacity: _enterFade,
      child: SlideTransition(
        position: _enterSlide,
        // CustomScrollView permite mezclar slivers:
        // - SliverToBoxAdapter: convierte cualquier widget normal en sliver
        // - SliverList: lista optimizada (lazy loading de items)
        // - SliverPadding: padding alrededor de slivers
        child: CustomScrollView(
          slivers: [
            // SafeArea como sliver: respeta el notch sin perder scroll
            SliverSafeArea(
              bottom: false, // El bottom nav tiene su propio SafeArea
              sliver: SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 24),
                    _buildGreetingBar(),
                    if (_isGuest) ...[
                      const SizedBox(height: 12),
                      _buildGuestBanner(),
                    ],
                    const SizedBox(height: 20),
                    _buildProgressCard(),
                    const SizedBox(height: 24),
                    _buildSectionHeader('CONTINUAR APRENDIENDO'),
                    const SizedBox(height: 12),
                    ..._lessons.map((l) => _buildLessonRow(l)),
                    const SizedBox(height: 24),
                    _buildSectionHeader('FRASE DE HOY'),
                    const SizedBox(height: 12),
                    _buildMotivationCard(),
                    const SizedBox(height: 100), // Espacio para el nav bar
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingBar() {
    return Row(
      children: [
        // Avatar con inicial del nombre
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.amberGlow,
            border: Border.all(color: AppColors.amberDim),
          ),
          child: Center(
            child: Text(
              _isGuest ? '?' : 'M',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.amber,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getGreeting(),
              style: GoogleFonts.spaceGrotesk(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
            Text(
              _isGuest ? 'Invitado' : 'Max Mustermann',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const Spacer(),
        // Streak badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.amberGlow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Text(
                '🔥',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(width: 4),
              Text(
                '7',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.amber,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Botón de notificaciones
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.textMuted,
            size: 18,
          ),
        ),
      ],
    );
  }

  /// Saludo dinámico basado en la hora del día.
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Guten Morgen,';
    if (hour < 18) return 'Guten Tag,';
    return 'Guten Abend,';
  }

  /// Banner informativo para usuarios invitados.
  Widget _buildGuestBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amber.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.amber.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.amber, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Modo invitado — crea una cuenta para guardar tu progreso.',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/register'),
            child: Text(
              'Unirse',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.amber,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    const double xp = 42;
    const double xpGoal = 100;
    const double progress = xp / xpGoal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Progreso de hoy',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${xp.toInt()} / ${xpGoal.toInt()} XP',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Barra de progreso con ClipRRect para bordes redondeados
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.bgElevated,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.amber),
              minHeight: 5,
            ),
          ),
          const SizedBox(height: 16),
          // Estadísticas en fila
          Row(
            children: [
              _statChip('A1', 'Nivel'),
              const SizedBox(width: 8),
              _statChip('7', 'Racha días'),
              const SizedBox(width: 8),
              _statChip('3/5', 'Lecciones'),
              const SizedBox(width: 8),
              _statChip('240', 'Palabras'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statChip(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 9,
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.spaceGrotesk(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        color: AppColors.textMuted,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildLessonRow(Map<String, dynamic> lesson) {
    final isLocked = lesson['locked'] as bool;
    final isActive = lesson['active'] as bool;
    final isCompleted = lesson['completed'] as bool;

    return GestureDetector(
      onTap: isLocked
          ? () => _showLockedMessage()
          : () => Navigator.pushNamed(context, '/lesson'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isActive ? AppColors.amberGlow : AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? AppColors.amber : AppColors.border,
            width: isActive ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            // Icono de la lección
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.amber.withOpacity(0.12)
                    : AppColors.bgElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  lesson['emoji'] as String,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson['title'] as String,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isLocked
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    lesson['subtitle'] as String,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            // Indicador de estado: activo, completado o bloqueado
            if (isActive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'EMPEZAR',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppColors.bgPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
              )
            else if (isCompleted)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 22,
              )
            else
              const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
          ],
        ),
      ),
    );
  }

  void _showLockedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Completa la lección anterior para desbloquear esta.',
          style: GoogleFonts.spaceGrotesk(),
        ),
        backgroundColor: AppColors.bgElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildMotivationCard() {
    // DateTime.now().weekday % _motivations.length → frase diferente cada día
    final phrase = _motivations[DateTime.now().weekday % _motivations.length];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Text('🇩🇪', style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"$phrase"',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Frase del día',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────── BOTTOM NAV ────────────────────────

  Widget _buildBottomNav() {
    const tabs = [
      {'icon': Icons.home_outlined, 'label': 'Inicio'},
      {'icon': Icons.menu_book_outlined, 'label': 'Lecciones'},
      {'icon': Icons.fitness_center_rounded, 'label': 'Práctica'},
      {'icon': Icons.star_outline_rounded, 'label': 'Logros'},
      {'icon': Icons.person_outline_rounded, 'label': 'Perfil'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: tabs.asMap().entries.map((entry) {
              final i = entry.key;
              final tab = entry.value;
              final isActive = _currentTab == i;

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentTab = i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // El dot indicador debajo del icono activo
                        Icon(
                          tab['icon'] as IconData,
                          size: 22,
                          color: isActive ? AppColors.amber : AppColors.textMuted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tab['label'] as String,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 9,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: isActive ? AppColors.amber : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ──────────────────────── PLACEHOLDER TABS ────────────────────────

  Widget _buildPlaceholderTab(String name, IconData icon) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            name,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Próximamente',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}