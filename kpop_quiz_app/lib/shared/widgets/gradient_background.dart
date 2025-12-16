import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Background com gradiente e efeitos de glow - K-Pop Fandom Style
class GradientBackground extends StatelessWidget {
  final Widget child;
  final bool showGlow;

  const GradientBackground({
    super.key,
    required this.child,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryBackground,
            Color(0xFF1A1028),
            AppColors.primaryBackground,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          // Glow effects
          if (showGlow) ...[
            Positioned(
              top: -80,
              left: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryAccent.withValues(alpha: 0.12),
                      AppColors.primaryAccent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -40,
              right: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.secondaryAccent.withValues(alpha: 0.1),
                      AppColors.secondaryAccent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ],
          // Content
          child,
        ],
      ),
    );
  }
}
