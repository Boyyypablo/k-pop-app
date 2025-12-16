import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/neon_button.dart';

/// Tela de resultado do quiz - Design K-pop moderno
class QuizResultScreen extends StatefulWidget {
  final int score;
  final int correctAnswers;
  final int totalQuestions;

  const QuizResultScreen({
    super.key,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percentage = widget.totalQuestions > 0
        ? (widget.correctAnswers / widget.totalQuestions * 100).toInt()
        : 0;

    String message;
    String emoji;
    Color color;
    String title;

    if (percentage >= 80) {
      title = 'Incrível!';
      message = 'Você é um verdadeiro expert em K-pop!';
      emoji = '🏆';
      color = AppColors.gold;
    } else if (percentage >= 60) {
      title = 'Muito Bom!';
      message = 'Continue assim, você está no caminho certo!';
      emoji = '⭐';
      color = AppColors.success;
    } else if (percentage >= 40) {
      title = 'Bom Trabalho!';
      message = 'Pratique mais para melhorar!';
      emoji = '💪';
      color = AppColors.info;
    } else {
      title = 'Não Desista!';
      message = 'Tente novamente e melhore sua pontuação!';
      emoji = '🎯';
      color = AppColors.primary;
    }

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                
                // Animated emoji
                AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              color.withValues(alpha: 0.3),
                              color.withValues(alpha: 0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.3),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 60),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 32),
                
                // Title
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                
                // Message
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Score card
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      gradient: AppColors.cardGradient,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: color.withValues(alpha: 0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.2),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Score
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                colors: [color, color.withValues(alpha: 0.7)],
                              ).createShader(bounds),
                              child: Text(
                                '${widget.score}',
                                style: const TextStyle(
                                  fontSize: 72,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  height: 1,
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 12, left: 8),
                              child: Text(
                                'pts',
                                style: TextStyle(
                                  fontSize: 24,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 28),
                        
                        // Divider
                        Container(
                          height: 1,
                          color: AppColors.surfaceHighlight,
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Stats
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatItem(
                                icon: Icons.check_circle_rounded,
                                value: '${widget.correctAnswers}/${widget.totalQuestions}',
                                label: 'Acertos',
                                color: AppColors.success,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 50,
                              color: AppColors.surfaceHighlight,
                            ),
                            Expanded(
                              child: _buildStatItem(
                                icon: Icons.percent_rounded,
                                value: '$percentage%',
                                label: 'Precisão',
                                color: AppColors.info,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const Spacer(),
                
                // Buttons
                NeonButton(
                  text: 'Jogar Novamente',
                  onPressed: () => context.go('/quiz'),
                  icon: Icons.replay_rounded,
                  color: AppColors.primary,
                ),
                
                const SizedBox(height: 14),
                
                NeonButton(
                  text: 'Voltar ao Início',
                  onPressed: () => context.go('/'),
                  icon: Icons.home_rounded,
                  isOutlined: true,
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
