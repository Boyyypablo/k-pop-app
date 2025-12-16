import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/providers.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/supabase_service.dart';

/// Tela de Ranking - Atualização em tempo real a cada 15 segundos
/// Estilo Gaming + Social Fandom
class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends ConsumerState<RankingScreen>
    with SingleTickerProviderStateMixin {
  List<AppUser> _leaderboard = [];
  bool _isLoading = true;
  Timer? _refreshTimer;
  int _secondsUntilRefresh = 15;
  late AnimationController _pulseController;
  String? _currentUserId;

  // Cores do tema
  static const Color _bgColor = Color(0xFF1B1B21);
  static const Color _cardBg = Color(0xFF2C2C35);
  static const Color _goldAccent = Color(0xFFFFB84C);
  static const Color _silverAccent = Color(0xFFC0C0C0);
  static const Color _bronzeAccent = Color(0xFFCD7F32);
  static const Color _purpleAccent = Color(0xFF8A2BE2);
  static const Color _pinkAccent = Color(0xFFFF69B4);
  static const Color _cyanNeon = Color(0xFF00FFFF);

  @override
  void initState() {
    super.initState();
    _currentUserId = SupabaseService.currentUser?.id;
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _loadLeaderboard();
    _startRefreshTimer();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _secondsUntilRefresh--;
        if (_secondsUntilRefresh <= 0) {
          _secondsUntilRefresh = 15;
          _loadLeaderboard();
        }
      });
    });
  }

  Future<void> _loadLeaderboard() async {
    try {
      final userRepository = ref.read(userRepositoryProvider);
      final leaderboard = await userRepository.getLeaderboard(limit: 100);

      if (mounted) {
        setState(() {
          _leaderboard = leaderboard;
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
    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          // Header com gradiente
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 200,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _purpleAccent,
                    Color(0xFFD91C80),
                    _pinkAccent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: CustomPaint(
                painter: _RankingPatternPainter(),
              ),
            ),
          ),

          // Conteúdo principal
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                _buildTopBar(),

                // Conteúdo
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: _goldAccent),
                        )
                      : _buildContent(),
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
          // Botão voltar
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

          // Título com ícone
          Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              const Text(
                'RANKING',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),

          const Spacer(),

          // Indicador de atualização
          _buildRefreshIndicator(),
        ],
      ),
    );
  }

  Widget _buildRefreshIndicator() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _secondsUntilRefresh = 15;
        });
        _loadLeaderboard();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _secondsUntilRefresh <= 3
                        ? _goldAccent.withOpacity(0.5 + (_pulseController.value * 0.5))
                        : Colors.greenAccent,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.greenAccent.withOpacity(0.5),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(width: 6),
            Text(
              '${_secondsUntilRefresh}s',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        const SizedBox(height: 10),

        // Top 3 em destaque
        if (_leaderboard.length >= 3) _buildTop3Podium(),

        const SizedBox(height: 20),

        // Lista do restante do ranking
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                // Header da lista
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _goldAccent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.format_list_numbered_rounded,
                          color: _goldAccent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Ranking Global',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _cyanNeon.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _cyanNeon.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _cyanNeon,
                                boxShadow: [
                                  BoxShadow(
                                    color: _cyanNeon.withOpacity(0.5),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'AO VIVO',
                              style: TextStyle(
                                color: _cyanNeon,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Lista - Mostra TODOS os usuários
                Expanded(
                  child: _leaderboard.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 20),
                          itemCount: _leaderboard.length,
                          itemBuilder: (context, index) {
                            final user = _leaderboard[index];
                            return _buildRankingItem(user, index + 1);
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTop3Podium() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2º lugar (esquerda)
          if (_leaderboard.length >= 2)
            _buildPodiumItem(_leaderboard[1], 2, _silverAccent, 100),

          const SizedBox(width: 10),

          // 1º lugar (centro - maior)
          if (_leaderboard.isNotEmpty)
            _buildPodiumItem(_leaderboard[0], 1, _goldAccent, 120),

          const SizedBox(width: 10),

          // 3º lugar (direita)
          if (_leaderboard.length >= 3)
            _buildPodiumItem(_leaderboard[2], 3, _bronzeAccent, 90),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(AppUser user, int position, Color color, double height) {
    final isCurrentUser = user.id == _currentUserId;
    final crownEmoji = position == 1 ? '👑' : (position == 2 ? '🥈' : '🥉');

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final glowIntensity = position == 1 ? 0.4 + (_pulseController.value * 0.2) : 0.3;

        return Container(
          width: position == 1 ? 110 : 95,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Coroa/Medalha
              Text(
                crownEmoji,
                style: TextStyle(fontSize: position == 1 ? 32 : 24),
              ),
              const SizedBox(height: 8),

              // Avatar
              Stack(
                alignment: Alignment.center,
                children: [
                  // Glow
                  Container(
                    width: position == 1 ? 75 : 60,
                    height: position == 1 ? 75 : 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(glowIntensity),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                  ),
                  // Avatar com borda
                  Container(
                    width: position == 1 ? 70 : 55,
                    height: position == 1 ? 70 : 55,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 3),
                      color: _cardBg,
                    ),
                    child: Center(
                      child: Text(
                        user.username?.substring(0, 1).toUpperCase() ?? '?',
                        style: TextStyle(
                          fontSize: position == 1 ? 28 : 22,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                  // Badge se for usuário atual
                  if (isCurrentUser)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _cyanNeon,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _cyanNeon.withOpacity(0.5),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 10,
                          color: Colors.black,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 8),

              // Nome
              Text(
                user.username ?? 'Jogador',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: position == 1 ? 14 : 12,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 4),

              // Pontuação
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('⭐', style: TextStyle(fontSize: 10)),
                    const SizedBox(width: 4),
                    Text(
                      '${user.totalScore}',
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRankingItem(AppUser user, int position) {
    final isCurrentUser = user.id == _currentUserId;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentUser ? _purpleAccent.withOpacity(0.15) : _bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentUser
              ? _purpleAccent.withOpacity(0.5)
              : Colors.white.withOpacity(0.05),
          width: isCurrentUser ? 2 : 1,
        ),
        boxShadow: isCurrentUser
            ? [
                BoxShadow(
                  color: _purpleAccent.withOpacity(0.2),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Posição
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _getPositionColor(position).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '#$position',
                style: TextStyle(
                  color: _getPositionColor(position),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _getPositionColor(position).withOpacity(0.2),
              border: Border.all(
                color: _getPositionColor(position).withOpacity(0.4),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                user.username?.substring(0, 1).toUpperCase() ?? '?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _getPositionColor(position),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Nome e stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.username ?? 'Jogador',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrentUser) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _cyanNeon,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'VOCÊ',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${user.gamesPlayed} jogos • ${user.correctAnswers} acertos',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Pontuação
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _goldAccent.withOpacity(0.15),
                  _goldAccent.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('⭐', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
                Text(
                  '${user.totalScore}',
                  style: const TextStyle(
                    color: _goldAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getPositionColor(int position) {
    if (position <= 3) return _goldAccent;
    if (position <= 10) return _pinkAccent;
    if (position <= 25) return _cyanNeon;
    return Colors.white.withOpacity(0.6);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          const Text(
            'Nenhum jogador ainda',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Seja o primeiro a entrar no ranking!',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => context.push('/quiz'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_pinkAccent, _purpleAccent],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: _pinkAccent.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_arrow_rounded, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Jogar Agora',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Painter para padrão decorativo no header
class _RankingPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    // Estrelas decorativas
    final starPositions = [
      Offset(size.width * 0.1, size.height * 0.3),
      Offset(size.width * 0.85, size.height * 0.2),
      Offset(size.width * 0.3, size.height * 0.7),
      Offset(size.width * 0.7, size.height * 0.6),
      Offset(size.width * 0.5, size.height * 0.4),
    ];

    for (int i = 0; i < starPositions.length; i++) {
      paint.color = Colors.white.withOpacity(0.1 + (i * 0.02));
      canvas.drawCircle(starPositions[i], 3.0 + (i % 3), paint);
    }

    // Linhas diagonais sutis
    paint.color = Colors.white.withOpacity(0.03);
    paint.strokeWidth = 1;
    for (int i = 0; i < 6; i++) {
      final startX = (i * 80).toDouble();
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + 150, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

