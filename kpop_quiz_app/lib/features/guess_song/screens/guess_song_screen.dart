import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/neon_button.dart';

/// Tela do modo Adivinhe a Música
class GuessSongScreen extends StatefulWidget {
  const GuessSongScreen({super.key});

  @override
  State<GuessSongScreen> createState() => _GuessSongScreenState();
}

class _GuessSongScreenState extends State<GuessSongScreen>
    with SingleTickerProviderStateMixin {
  bool _isPlaying = false;
  int _currentSong = 0;
  int _score = 0;
  int _correctAnswers = 0;
  String? _selectedAnswer;
  bool _showResult = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Dados de exemplo - em produção viria do Supabase
  final List<Map<String, dynamic>> _songs = [
    {
      'title': 'Dynamite',
      'artist': 'BTS',
      'options': ['Dynamite', 'Butter', 'Permission to Dance', 'Boy With Luv'],
      'correct': 'Dynamite',
    },
    {
      'title': 'How You Like That',
      'artist': 'BLACKPINK',
      'options': ['DDU-DU DDU-DU', 'Kill This Love', 'How You Like That', 'Lovesick Girls'],
      'correct': 'How You Like That',
    },
    {
      'title': 'Hype Boy',
      'artist': 'NewJeans',
      'options': ['Attention', 'Hype Boy', 'Cookie', 'Ditto'],
      'correct': 'Hype Boy',
    },
    {
      'title': 'Next Level',
      'artist': 'aespa',
      'options': ['Black Mamba', 'Savage', 'Next Level', 'Dreams Come True'],
      'correct': 'Next Level',
    },
    {
      'title': 'ANTIFRAGILE',
      'artist': 'LE SSERAFIM',
      'options': ['FEARLESS', 'ANTIFRAGILE', 'UNFORGIVEN', 'Eve, Psyche & The Bluebeard\'s wife'],
      'correct': 'ANTIFRAGILE',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    });
    
    // Simula reprodução de 10 segundos
    if (_isPlaying) {
      Future.delayed(const Duration(seconds: 10), () {
        if (mounted && _isPlaying) {
          setState(() {
            _isPlaying = false;
            _pulseController.stop();
            _pulseController.reset();
          });
        }
      });
    }
  }

  void _selectAnswer(String answer) {
    if (_showResult) return;
    
    final song = _songs[_currentSong];
    final isCorrect = answer == song['correct'];
    
    setState(() {
      _selectedAnswer = answer;
      _showResult = true;
      if (isCorrect) {
        _score += 100;
        _correctAnswers++;
      }
    });
    
    Future.delayed(const Duration(seconds: 2), () {
      _nextSong();
    });
  }

  void _nextSong() {
    if (_currentSong < _songs.length - 1) {
      setState(() {
        _currentSong++;
        _selectedAnswer = null;
        _showResult = false;
        _isPlaying = false;
      });
    } else {
      // Fim do jogo
      context.go('/quiz-result', extra: {
        'score': _score,
        'correctAnswers': _correctAnswers,
        'totalQuestions': _songs.length,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = _songs[_currentSong];
    
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.close),
                      color: AppColors.textPrimary,
                    ),
                    Text(
                      '${_currentSong + 1}/${_songs.length}',
                      style: const TextStyle(
                        fontSize: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '$_score pts',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 40),
                
                // Title
                const Text(
                  '🎵 Adivinhe a Música',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Artista: ${song['artist']}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.secondary,
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Play button
                Center(
                  child: AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _isPlaying ? _pulseAnimation.value : 1.0,
                        child: GestureDetector(
                          onTap: _togglePlay,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  _isPlaying 
                                      ? AppColors.success 
                                      : AppColors.primary,
                                  _isPlaying 
                                      ? AppColors.success.withValues(alpha: 0.7) 
                                      : AppColors.secondary,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (_isPlaying 
                                      ? AppColors.success 
                                      : AppColors.primary)
                                      .withValues(alpha: 0.5),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Icon(
                              _isPlaying ? Icons.pause : Icons.play_arrow,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Text(
                  _isPlaying ? '🎧 Tocando...' : 'Toque para ouvir',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isPlaying ? AppColors.success : AppColors.textMuted,
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Options
                const Text(
                  'Qual é a música?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                
                Expanded(
                  child: ListView.builder(
                    itemCount: (song['options'] as List).length,
                    itemBuilder: (context, index) {
                      final option = song['options'][index] as String;
                      final isCorrect = option == song['correct'];
                      final isSelected = _selectedAnswer == option;
                      
                      Color backgroundColor = AppColors.surface;
                      Color borderColor = AppColors.surfaceLight;
                      
                      if (_showResult) {
                        if (isCorrect) {
                          backgroundColor = AppColors.success.withValues(alpha: 0.2);
                          borderColor = AppColors.success;
                        } else if (isSelected && !isCorrect) {
                          backgroundColor = AppColors.error.withValues(alpha: 0.2);
                          borderColor = AppColors.error;
                        }
                      } else if (isSelected) {
                        backgroundColor = AppColors.primary.withValues(alpha: 0.2);
                        borderColor = AppColors.primary;
                      }
                      
                      return GestureDetector(
                        onTap: _showResult ? null : () => _selectAnswer(option),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor, width: 2),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.music_note, color: AppColors.textMuted),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  option,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (_showResult && isCorrect)
                                const Icon(Icons.check_circle, color: AppColors.success)
                              else if (_showResult && isSelected && !isCorrect)
                                const Icon(Icons.cancel, color: AppColors.error),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}




