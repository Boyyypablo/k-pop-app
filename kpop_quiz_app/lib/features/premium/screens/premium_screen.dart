import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/providers.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/supabase_service.dart';
import '../../../shared/widgets/neon_button.dart';

/// Tela K-POP PREMIUM
/// Explica os benefícios e como desbloquear
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen>
    with SingleTickerProviderStateMixin {
  AppUser? _user;
  bool _isLoading = true;
  late AnimationController _glowController;

  // Cores do tema Premium
  static const Color _bgColor = Color(0xFF1B1B21);
  static const Color _cardBg = Color(0xFF2C2C35);
  static const Color _goldAccent = Color(0xFFFFB84C);
  static const Color _pinkAccent = Color(0xFFFF69B4);
  static const Color _purpleAccent = Color(0xFF8A2BE2);
  static const Color _cyanNeon = Color(0xFF00FFFF);

  // Requisitos para Premium
  static const int _requiredPoints = 5000;
  static const int _requiredGames = 50;
  static const int _requiredCorrect = 200;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _loadUserData();
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userRepository = ref.read(userRepositoryProvider);
      final user = await userRepository.getUserProfile(userId);

      if (mounted) {
        setState(() {
          _user = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Calcula o progresso para Premium (0.0 a 1.0)
  double get _premiumProgress {
    if (_user == null) return 0.0;

    // Média ponderada dos 3 critérios
    final pointsProgress = (_user!.totalScore / _requiredPoints).clamp(0.0, 1.0);
    final gamesProgress = (_user!.gamesPlayed / _requiredGames).clamp(0.0, 1.0);
    final correctProgress = (_user!.correctAnswers / _requiredCorrect).clamp(0.0, 1.0);

    // Usa o maior progresso como base
    return [pointsProgress, gamesProgress, correctProgress]
        .reduce((a, b) => a > b ? a : b);
  }

  bool get _isPremium => _premiumProgress >= 1.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          // Header com gradiente premium
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                return Container(
                  height: 280,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _pinkAccent,
                        Color.lerp(_pinkAccent, _goldAccent, _glowController.value)!,
                        _purpleAccent,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CustomPaint(
                    painter: _PremiumPatternPainter(),
                  ),
                );
              },
            ),
          ),

          // Conteúdo principal
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                _buildTopBar(),

                // Conteúdo scrollável
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: _goldAccent),
                        )
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              const SizedBox(height: 20),

                              // Crown Icon animado
                              _buildPremiumBadge(),

                              const SizedBox(height: 20),

                              // Card principal
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: _cardBg,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.4),
                                      blurRadius: 20,
                                      offset: const Offset(0, -5),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    children: [
                                      // Status
                                      _buildStatusSection(),

                                      const SizedBox(height: 24),

                                      // O que é Premium
                                      _buildWhatIsPremium(),

                                      const SizedBox(height: 24),

                                      // Benefícios
                                      _buildBenefits(),

                                      const SizedBox(height: 24),

                                      // Como obter
                                      _buildHowToGet(),

                                      const SizedBox(height: 24),

                                      // Progresso
                                      _buildProgressSection(),

                                      const SizedBox(height: 24),

                                      // Botão de ação
                                      if (!_isPremium)
                                        NeonButton(
                                          text: 'Jogar para Desbloquear',
                                          onPressed: () => context.push('/quiz'),
                                          icon: Icons.play_arrow_rounded,
                                        ),

                                      if (_isPremium)
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [_goldAccent, _pinkAccent],
                                            ),
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: _goldAccent.withOpacity(0.4),
                                                blurRadius: 15,
                                              ),
                                            ],
                                          ),
                                          child: const Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text('👑', style: TextStyle(fontSize: 24)),
                                              SizedBox(width: 12),
                                              Text(
                                                'VOCÊ É PREMIUM!',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 18,
                                                  letterSpacing: 1,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                      const SizedBox(height: 40),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.go('/'),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const Spacer(),
          const Text(
            'K-POP PREMIUM',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildPremiumBadge() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Glow effect
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _goldAccent.withOpacity(0.3 + (_glowController.value * 0.3)),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
            // Badge container
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    _goldAccent,
                    _pinkAccent,
                    _goldAccent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white.withOpacity(0.3), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: _goldAccent.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Text('👑', style: TextStyle(fontSize: 50)),
              ),
            ),
            // Status badge
            Positioned(
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: _isPremium ? _goldAccent : _cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isPremium ? Colors.white : _pinkAccent,
                    width: 2,
                  ),
                ),
                child: Text(
                  _isPremium ? 'ATIVO' : '${(_premiumProgress * 100).toInt()}%',
                  style: TextStyle(
                    color: _isPremium ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusSection() {
    final isLoggedIn = SupabaseService.isAuthenticated;

    if (!isLoggedIn) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _pinkAccent.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.login_rounded, color: _pinkAccent, size: 32),
            const SizedBox(height: 8),
            const Text(
              'Faça login para acompanhar seu progresso!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            NeonButton(
              text: 'Fazer Login',
              onPressed: () => context.push('/login'),
              icon: Icons.login_rounded,
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildWhatIsPremium() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('O que é K-POP PREMIUM?', '💎'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'O K-POP PREMIUM é um status especial para os fãs mais dedicados! '
            'Ele é desbloqueado gratuitamente quando você joga e mostra seu conhecimento sobre K-pop. '
            'Quanto mais você joga, mais perto fica de se tornar PREMIUM!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBenefits() {
    final benefits = [
      {'icon': '👑', 'title': 'Badge Exclusivo', 'desc': 'Mostre seu status de fã dedicado'},
      {'icon': '🎤', 'title': 'Quizzes Especiais', 'desc': 'Acesso a perguntas exclusivas'},
      {'icon': '🎨', 'title': 'Temas Premium', 'desc': 'Personalize seu perfil'},
      {'icon': '♾️', 'title': 'Jogos Ilimitados', 'desc': 'Sem limite de partidas por dia'},
      {'icon': '📊', 'title': 'Estatísticas Avançadas', 'desc': 'Análise detalhada do seu desempenho'},
      {'icon': '🏆', 'title': 'Ranking VIP', 'desc': 'Destaque especial no ranking'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Benefícios Premium', '✨'),
        const SizedBox(height: 12),
        ...benefits.map((benefit) => _buildBenefitItem(
              benefit['icon']!,
              benefit['title']!,
              benefit['desc']!,
            )),
      ],
    );
  }

  Widget _buildBenefitItem(String icon, String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isPremium ? _goldAccent.withOpacity(0.3) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _pinkAccent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  desc,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (_isPremium)
            const Icon(Icons.check_circle, color: _goldAccent, size: 20),
        ],
      ),
    );
  }

  Widget _buildHowToGet() {
    final requirements = [
      {
        'icon': '⭐',
        'title': 'Acumule $_requiredPoints pontos',
        'current': _user?.totalScore ?? 0,
        'required': _requiredPoints,
        'color': _goldAccent,
      },
      {
        'icon': '🎮',
        'title': 'Jogue $_requiredGames partidas',
        'current': _user?.gamesPlayed ?? 0,
        'required': _requiredGames,
        'color': _cyanNeon,
      },
      {
        'icon': '✅',
        'title': 'Acerte $_requiredCorrect questões',
        'current': _user?.correctAnswers ?? 0,
        'required': _requiredCorrect,
        'color': _pinkAccent,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Como Desbloquear', '🔓'),
        const SizedBox(height: 8),
        const Text(
          'Complete QUALQUER UM dos requisitos abaixo:',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 12),
        ...requirements.map((req) => _buildRequirementItem(
              req['icon'] as String,
              req['title'] as String,
              req['current'] as int,
              req['required'] as int,
              req['color'] as Color,
            )),
      ],
    );
  }

  Widget _buildRequirementItem(
    String icon,
    String title,
    int current,
    int required,
    Color color,
  ) {
    final progress = (current / required).clamp(0.0, 1.0);
    final isCompleted = progress >= 1.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCompleted ? color : Colors.transparent,
          width: 2,
        ),
        boxShadow: isCompleted
            ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10)]
            : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted ? color : color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isCompleted ? '✓ Completo' : '$current / $required',
                  style: TextStyle(
                    color: isCompleted ? Colors.black : color,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [
                    BoxShadow(color: color.withOpacity(0.5), blurRadius: 4),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Seu Progresso Geral', '📈'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _pinkAccent.withOpacity(0.2),
                _purpleAccent.withOpacity(0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _pinkAccent.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${(_premiumProgress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: _isPremium ? _goldAccent : _pinkAccent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'para\nPREMIUM',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Progress bar grande
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Stack(
                  children: [
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _premiumProgress,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_pinkAccent, _goldAccent],
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: _pinkAccent.withOpacity(0.5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String emoji) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

/// Painter para padrão decorativo no header
class _PremiumPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    // Estrelas/coroas decorativas
    final patterns = [
      const Offset(30, 50),
      const Offset(100, 30),
      const Offset(200, 60),
      const Offset(280, 40),
      const Offset(350, 70),
      const Offset(80, 150),
      const Offset(250, 180),
      const Offset(320, 120),
    ];

    for (int i = 0; i < patterns.length; i++) {
      paint.color = Colors.white.withOpacity(0.1 + (i % 3) * 0.05);
      canvas.drawCircle(patterns[i], 4.0 + (i % 4), paint);
    }

    // Linhas diagonais
    paint.color = Colors.white.withOpacity(0.05);
    paint.strokeWidth = 1;
    for (int i = 0; i < 8; i++) {
      final startX = (i * 60).toDouble();
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + 180, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}



