import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/providers.dart';
import '../../../data/models/question_model.dart';
import '../../../data/models/answer_model.dart';
import '../../../data/models/game_session_model.dart';
import '../../../data/services/supabase_service.dart';
import '../../../shared/widgets/gradient_background.dart';

/// Tela do Quiz - Design K-pop moderno
class QuizScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? difficulty;

  const QuizScreen({
    super.key,
    this.categoryId,
    this.difficulty,
  });

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen>
    with SingleTickerProviderStateMixin {
  List<Question> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int _correctAnswers = 0;
  Answer? _selectedAnswer;
  bool _showResult = false;
  bool _isLoading = true;
  Timer? _timer;
  int _timeRemaining = AppConstants.timePerQuestion;
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: Duration(seconds: AppConstants.timePerQuestion),
    );
    _loadQuestions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      final repository = ref.read(questionRepositoryProvider);
      List<Question> questions;

      try {
        if (widget.categoryId != null) {
          questions = await repository.getQuestionsByCategory(
            widget.categoryId!,
            difficulty: widget.difficulty,
          );
        } else {
          questions = await repository.getRandomQuestions(
            difficulty: widget.difficulty,
          );
        }
      } catch (_) {
        questions = _getSampleQuestions();
      }

      if (questions.isEmpty) {
        questions = _getSampleQuestions();
      }

      setState(() {
        _questions = questions;
        _isLoading = false;
      });

      _startTimer();
    } catch (e) {
      setState(() {
        _questions = _getSampleQuestions();
        _isLoading = false;
      });
      _startTimer();
    }
  }

  List<Question> _getSampleQuestions() {
    return [
      Question(
        id: '1',
        categoryId: 'bts',
        questionText: 'Qual é o nome do fandom oficial do BTS?',
        difficulty: 'easy',
        questionType: 'multiple_choice',
        answers: [
          const Answer(id: '1a', questionId: '1', answerText: 'ARMY', isCorrect: true),
          const Answer(id: '1b', questionId: '1', answerText: 'BLINK', isCorrect: false),
          const Answer(id: '1c', questionId: '1', answerText: 'ONCE', isCorrect: false),
          const Answer(id: '1d', questionId: '1', answerText: 'EXO-L', isCorrect: false),
        ],
        createdAt: DateTime.now(),
      ),
      Question(
        id: '2',
        categoryId: 'blackpink',
        questionText: 'Em que ano o BLACKPINK debutou?',
        difficulty: 'easy',
        questionType: 'multiple_choice',
        answers: [
          const Answer(id: '2a', questionId: '2', answerText: '2016', isCorrect: true),
          const Answer(id: '2b', questionId: '2', answerText: '2015', isCorrect: false),
          const Answer(id: '2c', questionId: '2', answerText: '2017', isCorrect: false),
          const Answer(id: '2d', questionId: '2', answerText: '2018', isCorrect: false),
        ],
        createdAt: DateTime.now(),
      ),
      Question(
        id: '3',
        categoryId: 'twice',
        questionText: 'Quantas integrantes tem o TWICE?',
        difficulty: 'easy',
        questionType: 'multiple_choice',
        answers: [
          const Answer(id: '3a', questionId: '3', answerText: '9', isCorrect: true),
          const Answer(id: '3b', questionId: '3', answerText: '7', isCorrect: false),
          const Answer(id: '3c', questionId: '3', answerText: '8', isCorrect: false),
          const Answer(id: '3d', questionId: '3', answerText: '10', isCorrect: false),
        ],
        createdAt: DateTime.now(),
      ),
      Question(
        id: '4',
        categoryId: 'general',
        questionText: 'Qual grupo é conhecido como "Nation\'s Girl Group"?',
        difficulty: 'medium',
        questionType: 'multiple_choice',
        answers: [
          const Answer(id: '4a', questionId: '4', answerText: 'TWICE', isCorrect: true),
          const Answer(id: '4b', questionId: '4', answerText: 'BLACKPINK', isCorrect: false),
          const Answer(id: '4c', questionId: '4', answerText: 'Red Velvet', isCorrect: false),
          const Answer(id: '4d', questionId: '4', answerText: 'ITZY', isCorrect: false),
        ],
        createdAt: DateTime.now(),
      ),
      Question(
        id: '5',
        categoryId: 'bts',
        questionText: 'Qual é a música de debut do BTS?',
        difficulty: 'medium',
        questionType: 'multiple_choice',
        answers: [
          const Answer(id: '5a', questionId: '5', answerText: 'No More Dream', isCorrect: true),
          const Answer(id: '5b', questionId: '5', answerText: 'Boy In Luv', isCorrect: false),
          const Answer(id: '5c', questionId: '5', answerText: 'Danger', isCorrect: false),
          const Answer(id: '5d', questionId: '5', answerText: 'Dope', isCorrect: false),
        ],
        createdAt: DateTime.now(),
      ),
    ];
  }

  void _startTimer() {
    _timer?.cancel();
    _timeRemaining = AppConstants.timePerQuestion;
    _progressController.forward(from: 0);
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0) {
        setState(() => _timeRemaining--);
      } else {
        _onTimeUp();
      }
    });
  }

  void _onTimeUp() {
    _timer?.cancel();
    setState(() {
      _showResult = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      _nextQuestion();
    });
  }

  void _selectAnswer(Answer answer) {
    if (_showResult) return;

    _timer?.cancel();
    _progressController.stop();

    setState(() {
      _selectedAnswer = answer;
      _showResult = true;

      if (answer.isCorrect) {
        _correctAnswers++;
        _score += AppConstants.pointsPerCorrectAnswer +
            (_timeRemaining * AppConstants.bonusPointsForSpeed ~/ AppConstants.timePerQuestion);
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _showResult = false;
      });
      _startTimer();
    } else {
      _finishQuiz();
    }
  }

  Future<void> _finishQuiz() async {
    _timer?.cancel();

    final userId = SupabaseService.currentUser?.id;
    if (userId != null) {
      try {
        final userRepository = ref.read(userRepositoryProvider);
        await userRepository.saveGameSession(
          GameSession(
            id: const Uuid().v4(),
            userId: userId,
            categoryId: widget.categoryId,
            score: _score,
            correctAnswers: _correctAnswers,
            totalQuestions: _questions.length,
            gameMode: 'quiz',
            playedAt: DateTime.now(),
          ),
        );
      } catch (_) {}
    }

    if (mounted) {
      context.go('/quiz-result', extra: {
        'score': _score,
        'correctAnswers': _correctAnswers,
        'totalQuestions': _questions.length,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: GradientBackground(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Preparando perguntas...',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        body: GradientBackground(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                const SizedBox(height: 16),
                const Text(
                  'Nenhuma pergunta disponível',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Voltar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final letters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      body: GradientBackground(
        showGlow: false,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header
                _buildHeader(),
                
                const SizedBox(height: 20),
                
                // Progress bar
                _buildProgressBar(),
                
                const SizedBox(height: 24),
                
                // Question card
                _buildQuestionCard(question),
                
                const SizedBox(height: 24),
                
                // Answers
                Expanded(
                  child: ListView.builder(
                    itemCount: question.answers.length,
                    itemBuilder: (context, index) {
                      final answer = question.answers[index];
                      return _buildAnswerCard(
                        answer: answer,
                        letter: letters[index],
                        index: index,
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

  Widget _buildHeader() {
    final isLowTime = _timeRemaining <= 10;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Close button
        GestureDetector(
          onTap: () => _showExitDialog(),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.close_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ),
        ),
        
        // Timer
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: isLowTime 
                ? AppColors.error.withValues(alpha: 0.2)
                : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isLowTime ? AppColors.error : AppColors.surfaceHighlight,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.timer_outlined,
                color: isLowTime ? AppColors.error : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '$_timeRemaining',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isLowTime ? AppColors.error : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        
        // Score
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Text('⭐', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                '$_score',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    final progress = (_currentIndex + 1) / _questions.length;
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pergunta ${_currentIndex + 1} de ${_questions.length}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(3),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(Question question) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.surfaceHighlight,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Pergunta ${_currentIndex + 1}',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            question.questionText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerCard({
    required Answer answer,
    required String letter,
    required int index,
  }) {
    final isSelected = _selectedAnswer?.id == answer.id;
    final isCorrect = answer.isCorrect;
    final isWrong = isSelected && !isCorrect;
    
    Color bgColor = AppColors.surface;
    Color borderColor = AppColors.surfaceLight;
    Color letterBgColor = AppColors.surfaceLight;
    
    if (_showResult) {
      if (isCorrect) {
        bgColor = AppColors.success.withValues(alpha: 0.15);
        borderColor = AppColors.success;
        letterBgColor = AppColors.success;
      } else if (isWrong) {
        bgColor = AppColors.error.withValues(alpha: 0.15);
        borderColor = AppColors.error;
        letterBgColor = AppColors.error;
      }
    } else if (isSelected) {
      bgColor = AppColors.primary.withValues(alpha: 0.15);
      borderColor = AppColors.primary;
      letterBgColor = AppColors.primary;
    }

    return GestureDetector(
      onTap: _showResult ? null : () => _selectAnswer(answer),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          children: [
            // Letter circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: letterBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: (isSelected || (_showResult && isCorrect))
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // Answer text
            Expanded(
              child: Text(
                answer.answerText,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            // Result icon
            if (_showResult && isCorrect)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              )
            else if (_showResult && isWrong)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Sair do Quiz?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Seu progresso será perdido.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/');
            },
            child: const Text(
              'Sair',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
