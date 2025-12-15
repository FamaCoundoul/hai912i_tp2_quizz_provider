// ========================================
// quiz_provider.dart
// Provider pour la gestion d'état du Quiz
// ========================================

import 'package:flutter/foundation.dart';

import '../../data/models/question_model.dart';

class QuizProvider with ChangeNotifier {
  // État du quiz
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  int _timeRemaining = 30;
  bool _isTimerRunning = false;
  String _userName = '';

  // Getters
  List<Question> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  int get score => _score;
  String? get selectedAnswer => _selectedAnswer;
  int get timeRemaining => _timeRemaining;
  bool get isTimerRunning => _isTimerRunning;
  String get userName => _userName;

  Question? get currentQuestion {
    if (_questions.isEmpty || _currentQuestionIndex >= _questions.length) {
      return null;
    }
    return _questions[_currentQuestionIndex];
  }

  bool get isQuizFinished => _currentQuestionIndex >= _questions.length;

  int get totalQuestions => _questions.length;

  // Initialisation du quiz
  void initQuiz(List<Question> questions, String userName) {
    _questions = questions;
    _userName = userName;
    _currentQuestionIndex = 0;
    _score = 0;
    _selectedAnswer = null;
    _timeRemaining = 30;
    _isTimerRunning = true;
    notifyListeners();
  }

  // Démarrer le timer
  void startTimer() {
    _isTimerRunning = true;
    _timeRemaining = 30;
    notifyListeners();
  }

  // Décrémenter le timer
  void decrementTimer() {
    if (_timeRemaining > 0 && _selectedAnswer == null) {
      _timeRemaining--;
      notifyListeners();
    }
  }

  // Arrêter le timer
  void stopTimer() {
    _isTimerRunning = false;
    notifyListeners();
  }

  // Sélectionner une réponse
  void selectAnswer(String answer) {
    if (_selectedAnswer != null) return;

    _selectedAnswer = answer;
    _isTimerRunning = false;

    // Vérifier si la réponse est correcte
    if (currentQuestion != null && answer == currentQuestion!.correctAnswer) {
      _score++;
    }

    notifyListeners();
  }

  // Passer à la question suivante
  void nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      _selectedAnswer = null;
      _timeRemaining = 30;
      _isTimerRunning = true;
      notifyListeners();
    } else {
      // Quiz terminé
      _isTimerRunning = false;
      notifyListeners();
    }
  }

  // Reset du quiz
  void resetQuiz() {
    _currentQuestionIndex = 0;
    _score = 0;
    _selectedAnswer = null;
    _timeRemaining = 30;
    _isTimerRunning = false;
    _userName = '';
    notifyListeners();
  }

  // Vérifier si le temps est écoulé
  bool get isTimeUp => _timeRemaining == 0;
}