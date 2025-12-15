// ========================================
// main.dart
// Point d'entrée de l'application avec Provider
// ========================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'business_logic/providers/quiz_provider.dart';
import 'data/models/question_model.dart';
import 'data/repositories/question_repository.dart';
import 'presentation/pages/welcome_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Charger les questions depuis le repository
  final questionRepository = QuestionRepository();
  final List<Question> questions = await questionRepository.loadQuestions();

  runApp(MyApp(questions: questions));
}

class MyApp extends StatelessWidget {
  final List<Question> questions;

  const MyApp({Key? key, required this.questions}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider pour la gestion d'état du Quiz
        ChangeNotifierProvider(
          create: (_) => QuizProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Quiz App with Provider',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.teal,
          useMaterial3: true,
        ),
        home: WelcomePage(questions: questions),
      ),
    );
  }
}