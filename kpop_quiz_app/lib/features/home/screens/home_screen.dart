import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/providers.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/animations.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/supabase_service.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/animated_card.dart';
import '../widgets/home_header.dart';
import '../widgets/game_mode_card.dart';
import '../widgets/category_chip.dart';

/// Tela inicial - K-Pop Quiz App
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  AppUser? _user;
  int _rankPosition = 0;
  bool _isLoading = true;

  // Controllers de animação
  late AnimationController _floatingController;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadUserData();
  }

  void _initAnimations() {
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _floatingAnimation = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatingController.dispose();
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
      final rank = await userRepository.getUserRankPosition(userId);

      if (mounted) {
        setState(() {
          _user = user;
          _rankPosition = rank;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: GradientBackground(
        child: SafeArea(
          child: ResponsiveContent(
            maxWidth: 600,
            child: Column(
              children: [
                // Conteúdo scrollável
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadUserData,
                    color: AppColors.primaryAccent,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.isMobile ? 16 : 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),

                          // Header com animação
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 100),
                            child: const HomeHeader(),
                          ),

                          const SizedBox(height: 24),

                          // Stats Card com animação flutuante
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 200),
                            child: AnimatedBuilder(
                              animation: _floatingAnimation,
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(0, _floatingAnimation.value),
                                  child: child,
                                );
                              },
                              child: _buildStatsCard(context),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // Modos de Jogo
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 300),
                            child: _buildSectionTitle('Modos de Jogo', '🎮'),
                          ),

                          const SizedBox(height: 14),

                          // Game Modes Grid com animação staggered
                          _buildGameModesGrid(),

                          const SizedBox(height: 28),

                          // Grupos
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 500),
                            child: _buildSectionTitle('Escolha seu Grupo', '💜'),
                          ),

                          const SizedBox(height: 14),

                          // Category Chips
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 600),
                            child: _buildCategoryChips(),
                          ),

                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      // Bottom Navigation
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildSectionTitle(String title, String emoji) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          emoji,
          style: TextStyle(fontSize: Responsive.sp(20)),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: Responsive.sp(18),
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    final isLoggedIn = SupabaseService.isAuthenticated;

    final rankValue = _rankPosition > 0 ? '#$_rankPosition' : '-';
    final pointsValue = '${_user?.totalScore ?? 0}';
    final gamesValue = '${_user?.gamesPlayed ?? 0}';

    return GlowCard(
      glowColor: AppColors.primaryAccent,
      glowIntensity: 0.2,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Stats Row
          _isLoading
              ? const SizedBox(
                  height: 70,
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primaryAccent,
                    ),
                  ),
                )
              : Row(
                  children: [
                    Expanded(child: _buildStatItem('🏆', isLoggedIn ? rankValue : '-', 'Ranking', AppColors.warning)),
                    _buildDivider(),
                    Expanded(child: _buildStatItem('⭐', isLoggedIn ? pointsValue : '0', 'Pontos', AppColors.primaryAccent)),
                    _buildDivider(),
                    Expanded(child: _buildStatItem('🎮', isLoggedIn ? gamesValue : '0', 'Jogos', AppColors.info)),
                  ],
                ),

          const SizedBox(height: 18),

          // Play Button com animação
          AnimatedPressButton(
            onPressed: () async {
              await context.push('/quiz');
              _loadUserData();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Começar a jogar',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: Responsive.sp(15),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Mensagem de login
          if (!isLoggedIn) ...[
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => context.push('/login'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryBackground.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.login_rounded, color: AppColors.primaryAccent, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Faça login para salvar progresso',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: Responsive.sp(12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String emoji, String value, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(emoji, style: TextStyle(fontSize: Responsive.sp(22))),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: Responsive.sp(20),
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: Responsive.sp(11),
            color: AppColors.textTertiary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white.withOpacity(0.1),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildGameModesGrid() {
    final modes = [
      {
        'title': 'Quiz Clássico',
        'subtitle': 'Teste seu conhecimento',
        'emoji': '🎤',
        'color': AppColors.primaryAccent,
        'route': '/quiz',
        'delay': 350,
      },
      {
        'title': 'Adivinhe a Música',
        'subtitle': 'Ouça e descubra',
        'emoji': '🎵',
        'color': AppColors.secondaryAccent,
        'route': '/guess-song',
        'delay': 400,
      },
      {
        'title': 'Quem é Quem',
        'subtitle': 'Identifique o idol',
        'emoji': '👤',
        'color': AppColors.info,
        'route': null,
        'delay': 450,
      },
      {
        'title': 'Desafio Diário',
        'subtitle': 'Novas perguntas',
        'emoji': '🔥',
        'color': AppColors.warning,
        'route': null,
        'delay': 500,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.isMobile ? 2 : 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: Responsive.isMobile ? 1.1 : 1.2,
      ),
      itemCount: modes.length,
      itemBuilder: (context, index) {
        final mode = modes[index];
        return FadeSlideIn(
          delay: Duration(milliseconds: mode['delay'] as int),
          child: GameModeCard(
            title: mode['title'] as String,
            subtitle: mode['subtitle'] as String,
            icon: Icons.quiz_rounded,
            emoji: mode['emoji'] as String,
            color: mode['color'] as Color,
            onTap: () {
              final route = mode['route'] as String?;
              if (route != null) {
                context.push(route);
              } else {
                _showComingSoon(context);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildCategoryChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          CategoryChip(
            label: 'BTS',
            color: AppColors.groupColors['BTS']!,
            onTap: () => context.push('/quiz?categoryId=BTS'),
          ),
          CategoryChip(
            label: 'BLACKPINK',
            color: AppColors.groupColors['BLACKPINK']!,
            onTap: () => context.push('/quiz?categoryId=BLACKPINK'),
          ),
          CategoryChip(
            label: 'TWICE',
            color: AppColors.groupColors['TWICE']!,
            onTap: () => context.push('/quiz?categoryId=TWICE'),
          ),
          CategoryChip(
            label: 'NewJeans',
            color: AppColors.groupColors['NewJeans']!,
            onTap: () => context.push('/quiz?categoryId=NewJeans'),
          ),
          CategoryChip(
            label: 'aespa',
            color: AppColors.groupColors['aespa']!,
            onTap: () => context.push('/quiz?categoryId=aespa'),
          ),
          CategoryChip(
            label: 'Stray Kids',
            color: AppColors.groupColors['Stray Kids']!,
            onTap: () => context.push('/quiz?categoryId=Stray Kids'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_rounded, 'Início', true, () => _loadUserData()),
              _buildNavItem(Icons.leaderboard_rounded, 'Ranking', false, () => context.push('/ranking')),
              _buildNavItem(Icons.emoji_events_rounded, 'Conquistas', false, () => context.push('/profile')),
              _buildNavItem(Icons.person_rounded, 'Perfil', false, () => context.push('/profile')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryAccent.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.primaryAccent : AppColors.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: Responsive.sp(11),
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppColors.primaryAccent : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('🚧', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 14),
            const Text(
              'Em breve! Estamos trabalhando nisso.',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: AppColors.secondaryBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
