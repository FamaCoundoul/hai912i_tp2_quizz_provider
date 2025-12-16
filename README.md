# Application Quiz Flutter avec Provider

## 📱 Vue d'ensemble

Application de quiz interactive refactorisée pour utiliser **Provider** comme solution de gestion d'état avancée, remplaçant l'utilisation initiale de `setState()`.

<div style="display: flex; gap: 20px;">
  <img src="./accueil.png" width="250" alt="accueil"/>
  <img src="./quizz.png" width="250" alt="quizz"/>
  <img src="./classe.png" width="250" alt="classement"/>
</div>

## 🏗️ Architecture du Projet

Le projet est organisé selon l'architecture recommandée du TP2 :

```
lib/
├── business_logic/
│   └── providers/
│       └── quiz_provider.dart       # Provider principal pour le Quiz
├── data/
│   ├── models/
│   │   └── question_model.dart      # Modèle de données
│   └── repositories/
│       └── question_repository.dart  # Repository pour charger les données
├── presentation/
│   ├── constants/
│   │   └── app_colors.dart          # Constantes de couleurs
│   └── pages/
│       ├── welcome_page.dart        # Page d'accueil
│       ├── quiz_page.dart           # Page de quiz
│       └── leaderboard_page.dart    # Page de classement
└── main.dart                         # Point d'entrée avec Provider
```

## 🎯 Objectif : Migration vers Provider

### Avant (avec setState)
```dart
class _QuizPageState extends State<QuizPage> {
  int _currentIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  
  void _selectAnswer(String answer) {
    setState(() {
      _selectedAnswer = answer;
      if (answer == correctAnswer) _score++;
    });
  }
}
```

### Après (avec Provider)
```dart
class QuizProvider with ChangeNotifier {
  int _currentQuestionIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  
  void selectAnswer(String answer) {
    _selectedAnswer = answer;
    if (answer == currentQuestion!.correctAnswer) _score++;
    notifyListeners(); // ✨ Provider gère la mise à jour de l'UI
  }
}
```

## 🔑 Avantages de Provider

### 1. **Séparation des Préoccupations**
- **Business Logic** séparée de l'UI
- Code plus maintenable et testable
- Responsabilités clairement définies

### 2. **Gestion d'État Centralisée**
- Un seul point de vérité pour l'état du quiz
- Plus besoin de passer des callbacks entre widgets
- État partagé facilement entre plusieurs pages

### 3. **Performance Améliorée**
- Reconstruction sélective des widgets avec `Consumer`
- Meilleure gestion de la mémoire
- Évite les reconstructions inutiles

### 4. **Code Plus Propre**
- Moins de code boilerplate
- Logique métier réutilisable
- Tests unitaires simplifiés

## 📦 QuizProvider - Le Cœur de l'Application

### État Géré
```dart
class QuizProvider with ChangeNotifier {
  // État du quiz
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  int _timeRemaining = 30;
  bool _isTimerRunning = false;
  String _userName = '';
  
  // Getters publics
  Question? get currentQuestion { ... }
  bool get isQuizFinished { ... }
  int get totalQuestions { ... }
}
```

### Méthodes Principales

#### 1. **Initialisation du Quiz**
```dart
void initQuiz(List<Question> questions, String userName) {
  _questions = questions;
  _userName = userName;
  _currentQuestionIndex = 0;
  _score = 0;
  _selectedAnswer = null;
  _timeRemaining = 30;
  _isTimerRunning = true;
  notifyListeners(); // Notifie tous les listeners
}
```

#### 2. **Sélection de Réponse**
```dart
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
```

#### 3. **Navigation entre Questions**
```dart
void nextQuestion() {
  if (_currentQuestionIndex < _questions.length - 1) {
    _currentQuestionIndex++;
    _selectedAnswer = null;
    _timeRemaining = 30;
    _isTimerRunning = true;
    notifyListeners();
  }
}
```

#### 4. **Gestion du Timer**
```dart
void decrementTimer() {
  if (_timeRemaining > 0 && _selectedAnswer == null) {
    _timeRemaining--;
    notifyListeners();
  }
}
```

## 🎨 Utilisation dans les Widgets

### 1. Configuration dans main.dart
```dart
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: MyApp(),
    ),
  );
}
```

### 2. Accès en Lecture et Écriture
```dart
// Dans WelcomePage - Initialisation
final quizProvider = Provider.of<QuizProvider>(context, listen: false);
quizProvider.initQuiz(widget.questions, _nameController.text.trim());
```

### 3. Écoute des Changements avec Consumer
```dart
// Dans QuizPage - Reconstruction automatique lors des changements
@override
Widget build(BuildContext context) {
  return Consumer<QuizProvider>(
    builder: (context, quizProvider, child) {
      final question = quizProvider.currentQuestion;
      
      return Scaffold(
        body: Column(
          children: [
            // Timer qui se met à jour automatiquement
            Text('${quizProvider.timeRemaining}'),
            
            // Indicateur de progression
            Text('${quizProvider.currentQuestionIndex + 1}/${quizProvider.totalQuestions}'),
            
            // Options de réponse
            ListView.builder(
              itemCount: question.options.length,
              itemBuilder: (context, index) {
                return OptionWidget(
                  option: question.options[index],
                  isSelected: quizProvider.selectedAnswer == question.options[index],
                );
              },
            ),
          ],
        ),
      );
    },
  );
}
```

### 4. Accès Sans Reconstruction
```dart
// Quand on veut juste appeler une méthode sans écouter les changements
onPressed: () {
  final quizProvider = Provider.of<QuizProvider>(context, listen: false);
  quizProvider.selectAnswer(option);
}
```

## 🔄 Flux de Données

```
User Action (Tap sur réponse)
       ↓
Provider.selectAnswer(answer)
       ↓
État interne mis à jour (_selectedAnswer, _score)
       ↓
notifyListeners() appelé
       ↓
Consumer<QuizProvider> détecte le changement
       ↓
Widget rebuild automatiquement
       ↓
UI mise à jour (couleurs, icônes, score)
```

## 📊 Comparaison setState vs Provider

| Aspect | setState | Provider |
|--------|----------|----------|
| **Scope** | Widget local uniquement | Tout l'arbre de widgets |
| **Partage d'état** | Difficile (callbacks) | Facile (Consumer) |
| **Testabilité** | Moyenne | Excellente |
| **Performance** | Reconstruction complète | Sélective avec Consumer |
| **Complexité** | Simple pour petit état | Meilleur pour état complexe |
| **Code** | Plus de boilerplate | Plus propre |

## 🛠️ Installation et Configuration

### 1. Ajouter la dépendance
```yaml
# pubspec.yaml
dependencies:
  provider: ^6.1.1
```

### 2. Structure des dossiers
```bash
mkdir -p lib/business_logic/providers
mkdir -p lib/data/models
mkdir -p lib/data/repositories
mkdir -p lib/presentation/pages
mkdir -p lib/presentation/constants
```

### 3. Installer les packages
```bash
flutter pub get
```

### 4. Lancer l'application
```bash
flutter run
```

## 🎯 Points Clés de l'Implémentation

### ✅ Bonnes Pratiques Utilisées

1. **Encapsulation** : Variables privées avec getters publics
```dart
int _score = 0;
int get score => _score;
```

2. **Immutabilité** : Ne pas exposer les listes modifiables
```dart
List<Question> get questions => _questions; // ⚠️ Attention
List<Question> get questions => List.unmodifiable(_questions); // ✅ Mieux
```

3. **Optimisation** : `listen: false` quand pas besoin d'écouter
```dart
Provider.of<QuizProvider>(context, listen: false).selectAnswer(option);
```

4. **Cleanup** : Gestion du cycle de vie
```dart
@override
void dispose() {
  _timer?.cancel(); // Important pour éviter les fuites mémoire
  super.dispose();
}
```

## 🔍 Différences avec BLoC

Provider et BLoC résolvent le même problème mais différemment :

| Provider | BLoC |
|----------|------|
| Plus simple | Plus structuré |
| `notifyListeners()` | `Stream` et `Sink` |
| `Consumer` | `BlocBuilder` |
| Moins verbeux | Plus de boilerplate |
| Idéal pour état moyen | Idéal pour état complexe |

## 🚀 Améliorations Possibles

- [ ] Ajouter des tests unitaires pour QuizProvider
- [ ] Implémenter un HistoryProvider pour l'historique des scores
- [ ] Ajouter un ThemeProvider pour le mode sombre/clair
- [ ] Créer un SettingsProvider pour les préférences utilisateur
- [ ] Implémenter la persistance avec SharedPreferences
- [ ] Ajouter des animations avec AnimatedBuilder

## 📚 Concepts Provider Utilisés

### 1. **ChangeNotifier**
Classe de base qui implémente le pattern Observer
```dart
class QuizProvider with ChangeNotifier { ... }
```

### 2. **ChangeNotifierProvider**
Widget qui fournit le Provider aux descendants
```dart
ChangeNotifierProvider(create: (_) => QuizProvider())
```

### 3. **Consumer**
Widget qui écoute et reconstruit lors des changements
```dart
Consumer<QuizProvider>(builder: (context, provider, child) { ... })
```

### 4. **Provider.of**
Méthode pour accéder au Provider
```dart
Provider.of<QuizProvider>(context, listen: false)
```

### 5. **MultiProvider**
Pour fournir plusieurs Providers
```dart
MultiProvider(providers: [provider1, provider2], child: ...)
```

## 🎓 Apprentissages Clés

1. **Séparation UI/Logic** : Provider force une meilleure architecture
2. **État Réactif** : L'UI se met à jour automatiquement
3. **Code Réutilisable** : Le Provider peut être utilisé partout
4. **Tests Faciles** : La logique peut être testée indépendamment
5. **Performance** : Reconstruction optimisée des widgets

## 📖 Ressources

- [Documentation officielle Provider](https://pub.dev/packages/provider)
- [Flutter State Management](https://flutter.dev/docs/development/data-and-backend/state-mgmt)
- [Provider Architecture](https://www.filledstacks.com/post/flutter-architecture-my-provider-implementation-guide/)

##  Licence

Ce projet est développé à des fins pédagogiques.

---

**Développé avec ❤️ en Flutter + Provider**