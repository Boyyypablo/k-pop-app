import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Timer circular do quiz
class QuizTimer extends StatelessWidget {
  final int timeRemaining;
  final int totalTime;

  const QuizTimer({
    super.key,
    required this.timeRemaining,
    this.totalTime = 30,
  });

  @override
  Widget build(BuildContext context) {
    final progress = timeRemaining / totalTime;
    final isLowTime = timeRemaining <= 10;
    
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          CircularProgressIndicator(
            value: 1,
            strokeWidth: 4,
            color: AppColors.surfaceLight,
          ),
          // Progress circle
          TweenAnimationBuilder<double>(
            tween: Tween(begin: progress, end: progress),
            duration: const Duration(milliseconds: 300),
            builder: (context, value, child) {
              return CircularProgressIndicator(
                value: value,
                strokeWidth: 4,
                color: isLowTime ? AppColors.error : AppColors.primary,
                strokeCap: StrokeCap.round,
              );
            },
          ),
          // Time text
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: isLowTime ? 22 : 20,
              fontWeight: FontWeight.bold,
              color: isLowTime ? AppColors.error : AppColors.textPrimary,
            ),
            child: Text('$timeRemaining'),
          ),
        ],
      ),
    );
  }
}




