import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

/// Splash Screen com animações neon K-Pop
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Controllers de animação
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _fadeController;
  late AnimationController _rotateController;
  late AnimationController _scaleController;

  // Animações
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // Cores neon
  static const Color _neonPink = Color(0xFFFF00FF);
  static const Color _neonPurple = Color(0xFF9D00FF);
  static const Color _neonCyan = Color(0xFF00FFFF);
  static const Color _neonYellow = Color(0xFFFFFF00);

  // Partículas
  final List<NeonParticle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _generateParticles();
    _navigateToHome();
  }

  void _initAnimations() {
    // Pulse (pisca-pisca principal)
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Glow (brilho animado)
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 15.0, end: 35.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Fade in inicial
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..forward();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    // Rotação sutil
    _rotateController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    // Scale (entrada com bounce)
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
  }

  void _generateParticles() {
    for (int i = 0; i < 30; i++) {
      _particles.add(NeonParticle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: _random.nextDouble() * 8 + 2,
        speed: _random.nextDouble() * 0.02 + 0.005,
        color: [_neonPink, _neonPurple, _neonCyan, _neonYellow][_random.nextInt(4)],
        opacity: _random.nextDouble() * 0.5 + 0.3,
      ));
    }
  }

  void _navigateToHome() {
    Timer(const Duration(milliseconds: 3500), () {
      if (mounted) {
        context.go('/');
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    _fadeController.dispose();
    _rotateController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Stack(
        children: [
          // Background gradient
          _buildBackground(),

          // Partículas neon flutuantes
          _buildParticles(),

          // Círculos de luz de fundo
          _buildBackgroundGlows(),

          // Conteúdo principal
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _fadeController,
                _scaleController,
                _pulseController,
                _glowController,
              ]),
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Imagem com efeito neon
                        _buildNeonImage(),

                        const SizedBox(height: 40),

                        // Texto K-POP QUIZ
                        _buildNeonText(),

                        const SizedBox(height: 20),

                        // Loading indicator
                        _buildLoadingIndicator(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Overlay de scanlines (efeito retro)
          _buildScanlines(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.5,
          colors: [
            Color(0xFF1A0A2E),
            Color(0xFF0D0D1A),
            Color(0xFF050510),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundGlows() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Stack(
          children: [
            // Glow rosa/magenta
            Positioned(
              top: -100,
              left: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _neonPink.withOpacity(0.3 * _pulseAnimation.value),
                      blurRadius: 100 + _glowAnimation.value,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
            // Glow ciano
            Positioned(
              bottom: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _neonCyan.withOpacity(0.3 * _pulseAnimation.value),
                      blurRadius: 100 + _glowAnimation.value,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
            // Glow roxo central
            Positioned(
              top: MediaQuery.of(context).size.height * 0.3,
              left: MediaQuery.of(context).size.width * 0.2,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _neonPurple.withOpacity(0.2 * _pulseAnimation.value),
                      blurRadius: 80 + _glowAnimation.value,
                      spreadRadius: 30,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: NeonParticlesPainter(
            particles: _particles,
            pulseValue: _pulseAnimation.value,
          ),
        );
      },
    );
  }

  Widget _buildNeonImage() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              // Glow rosa
              BoxShadow(
                color: _neonPink.withOpacity(0.6 * _pulseAnimation.value),
                blurRadius: _glowAnimation.value,
                spreadRadius: 2,
              ),
              // Glow amarelo
              BoxShadow(
                color: _neonYellow.withOpacity(0.4 * _pulseAnimation.value),
                blurRadius: _glowAnimation.value * 0.8,
                spreadRadius: 1,
              ),
              // Glow ciano interno
              BoxShadow(
                color: _neonCyan.withOpacity(0.3 * _pulseAnimation.value),
                blurRadius: _glowAnimation.value * 0.5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Imagem principal
                Image.asset(
                  'assets/images/neon.png',
                  width: 220,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.transparent,
                      child: const Center(
                        child: Text('💜', style: TextStyle(fontSize: 80)),
                      ),
                    );
                  },
                ),
                // Overlay de brilho
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.1 * _pulseAnimation.value),
                        Colors.transparent,
                        _neonPink.withOpacity(0.1 * _pulseAnimation.value),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNeonText() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Column(
          children: [
            // K-POP
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  _neonPink,
                  _neonPurple,
                  _neonCyan,
                ],
              ).createShader(bounds),
              child: Text(
                'K-POP',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 8,
                  shadows: [
                    Shadow(
                      color: _neonPink.withOpacity(_pulseAnimation.value),
                      blurRadius: _glowAnimation.value,
                    ),
                    Shadow(
                      color: _neonCyan.withOpacity(_pulseAnimation.value * 0.7),
                      blurRadius: _glowAnimation.value * 0.8,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 5),
            // QUIZ
            Text(
              'QUIZ',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 12,
                shadows: [
                  Shadow(
                    color: _neonYellow.withOpacity(_pulseAnimation.value),
                    blurRadius: _glowAnimation.value * 0.8,
                  ),
                  Shadow(
                    color: _neonPink.withOpacity(_pulseAnimation.value * 0.5),
                    blurRadius: _glowAnimation.value * 0.5,
                    offset: const Offset(1, 1),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Column(
          children: [
            // Dots animados
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final delay = index * 0.3;
                    final value = ((_pulseController.value + delay) % 1.0);
                    final scale = 0.5 + (value * 0.5);
                    
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: [_neonPink, _neonCyan, _neonYellow][index].withOpacity(scale),
                        boxShadow: [
                          BoxShadow(
                            color: [_neonPink, _neonCyan, _neonYellow][index].withOpacity(scale * 0.8),
                            blurRadius: 10 * scale,
                            spreadRadius: 2 * scale,
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 20),
            // Texto "Carregando..."
            Text(
              'Carregando...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.6),
                letterSpacing: 2,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildScanlines() {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.03,
        child: CustomPaint(
          size: Size.infinite,
          painter: ScanlinesPainter(),
        ),
      ),
    );
  }
}

/// Partícula neon flutuante
class NeonParticle {
  double x;
  double y;
  final double size;
  final double speed;
  final Color color;
  final double opacity;

  NeonParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
    required this.opacity,
  });
}

/// Painter para partículas neon
class NeonParticlesPainter extends CustomPainter {
  final List<NeonParticle> particles;
  final double pulseValue;

  NeonParticlesPainter({
    required this.particles,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      // Atualizar posição
      particle.y -= particle.speed;
      if (particle.y < 0) {
        particle.y = 1.0;
        particle.x = math.Random().nextDouble();
      }

      final paint = Paint()
        ..color = particle.color.withOpacity(particle.opacity * pulseValue)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, particle.size * 2);

      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.size * pulseValue,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant NeonParticlesPainter oldDelegate) => true;
}

/// Painter para efeito de scanlines (CRT/retro)
class ScanlinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

