import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Botão de resposta do quiz
class AnswerButton extends StatelessWidget {
  final String text;
  final String letter;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final bool showResult;

  const AnswerButton({
    super.key,
    required this.text,
    required this.letter,
    this.onTap,
    this.isSelected = false,
    this.isCorrect = false,
    this.isWrong = false,
    this.showResult = false,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = AppColors.surfaceLight;
    Color backgroundColor = AppColors.surface;
    Color textColor = AppColors.textPrimary;
    
    if (showResult) {
      if (isCorrect) {
        borderColor = AppColors.success;
        backgroundColor = AppColors.success.withValues(alpha: 0.2);
      } else if (isWrong) {
        borderColor = AppColors.error;
        backgroundColor = AppColors.error.withValues(alpha: 0.2);
      }
    } else if (isSelected) {
      borderColor = AppColors.primary;
      backgroundColor = AppColors.primary.withValues(alpha: 0.2);
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: borderColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: showResult && isCorrect
                        ? AppColors.success
                        : showResult && isWrong
                            ? AppColors.error
                            : isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (showResult && isCorrect)
              const Icon(Icons.check_circle, color: AppColors.success)
            else if (showResult && isWrong)
              const Icon(Icons.cancel, color: AppColors.error),
          ],
        ),
      ),
    );
  }
}




