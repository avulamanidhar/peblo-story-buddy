// lib/models/quiz_model.dart
// Represents the quiz data loaded from assets/data/quiz.json
// Fully data-driven — supports 3, 4, or 5 options without any code changes

class QuizModel {
  final String question;
  final List<String> options;
  final String answer;

  const QuizModel({
    required this.question,
    required this.options,
    required this.answer,
  });

  // Factory constructor to parse JSON map into a QuizModel object
  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      question: json['question'] as String,
      // Cast options as List<String> — works for any number of options
      options: List<String>.from(json['options']),
      answer: json['answer'] as String,
    );
  }
}