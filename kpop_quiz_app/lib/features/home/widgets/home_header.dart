import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/supabase_service.dart';

/// Header da Home - K-Pop Fandom Style
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = SupabaseService.isAuthenticated;

    return Row(
      children: [
        // Logo
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppColors.primaryShadow,
          ),
          child: const Center(
            child: Text('💜', style: TextStyle(fontSize: 22)),
          ),
        ),
        
        const SizedBox(width: 12),
        
        // Title
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => AppColors.accentGradient.createShader(bounds),
                child: const Text(
                  'K-POP QUIZ',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Text(
                isLoggedIn ? 'Bem-vindo de volta!' : 'Teste seus conhecimentos',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        
        // Avatar/Login Button
        GestureDetector(
          onTap: () {
            if (isLoggedIn) {
              context.push('/profile');
            } else {
              context.push('/login');
            }
          },
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.tertiaryBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.secondaryAccent.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Icon(
              isLoggedIn ? Icons.person_rounded : Icons.login_rounded,
              color: AppColors.secondaryAccent,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
