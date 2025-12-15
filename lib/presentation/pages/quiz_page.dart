// ========================================
// quiz_page.dart
// Page de quiz avec Provider
// ========================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/providers/quiz_provider.dart';
import '../constants/app_colors.dart';
import 'leaderboard_page.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({Key? key}) : super(key: key);

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final quizProvider = Provider.of<QuizProvider>(context, listen: false);

      if (quizProvider.isTimerRunning && quizProvider.timeRemaining > 0) {
        quizProvider.decrementTimer();
      } else if (quizProvider.timeRemaining == 0 && quizProvider.selectedAnswer == null) {
        // Temps écoulé, passer à la question suivante
        _handleNextQuestion();
      }
    });
  }

  void _handleNextQuestion() {
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);

    if (quizProvider.currentQuestionIndex < quizProvider.totalQuestions - 1) {
      quizProvider.nextQuestion();
    } else {
      // Quiz terminé
      _timer?.cancel();
      _showResultPage();
    }
  }

  void _showResultPage() {
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LeaderboardPage(
          userName: quizProvider.userName,
          userScore: quizProvider.score,
          totalQuestions: quizProvider.totalQuestions,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(
      builder: (context, quizProvider, child) {
        final question = quizProvider.currentQuestion;

        if (question == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.lightBeige,
          appBar: AppBar(
            backgroundColor: AppColors.lightBeige,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                const Icon(Icons.arrow_back_ios, size: 14, color: AppColors.textDark),
                const SizedBox(width: 4),
                const Text(
                  'Previous',
                  style: TextStyle(color: AppColors.textDark, fontSize: 14),
                ),
                const Spacer(),
                Text(
                  '${quizProvider.currentQuestionIndex + 1}/${quizProvider.totalQuestions}',
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              // Timer circulaire
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: quizProvider.timeRemaining / 30,
                          strokeWidth: 6,
                          backgroundColor: Colors.grey.shade300,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mediumTeal),
                        ),
                      ),
                      Text(
                        '${quizProvider.timeRemaining}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Affichage du score
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.mediumTeal,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      color: AppColors.accentYellow,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Score: ${quizProvider.score}/${quizProvider.totalQuestions}',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Icône de la question
              Container(
                margin: const EdgeInsets.symmetric(vertical: 20),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    question.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const Icon(Icons.image, size: 40, color: Colors.grey);
                    },
                  ),
                ),
              ),

              // Carte de question
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  question.questionText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                    height: 1.5,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Options de réponse
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: question.options.length,
                  itemBuilder: (context, index) {
                    final option = question.options[index];
                    final isSelected = quizProvider.selectedAnswer == option;
                    final isCorrect = option == question.correctAnswer;

                    Color backgroundColor = Colors.white;
                    if (quizProvider.selectedAnswer != null) {
                      if (isCorrect) {
                        backgroundColor = AppColors.correctGreen;
                      } else if (isSelected && !isCorrect) {
                        backgroundColor = Colors.red.shade300;
                      }
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          quizProvider.selectAnswer(option);

                          // Attendre 1.5s puis passer à la question suivante
                          Future.delayed(const Duration(milliseconds: 1500), () {
                            if (mounted) {
                              _handleNextQuestion();
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppColors.mediumTeal : Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: quizProvider.selectedAnswer != null &&
                                        (isCorrect || isSelected)
                                        ? Colors.white
                                        : AppColors.textDark,
                                  ),
                                ),
                              ),
                              if (quizProvider.selectedAnswer != null && isCorrect)
                                const Icon(Icons.check_circle, color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bouton Next
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: quizProvider.selectedAnswer != null
                        ? _handleNextQuestion
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkTeal,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}