// lib/utils/app_constants.dart
// All app-wide constants live here.
// Colors, text styles, sizing — one place to change everything.

import 'package:flutter/material.dart';

class AppColors {
  // Private constructor — prevents instantiation
  AppColors._();

  // Primary palette — child-friendly, bright
  static const Color primary = Color(0xFF6C63FF);      // Purple
  static const Color primaryLight = Color(0xFF9C94FF);  // Light purple
  static const Color secondary = Color(0xFFFF6584);     // Pink
  static const Color accent = Color(0xFFFFD93D);        // Yellow
  static const Color success = Color(0xFF6BCB77);       // Green
  static const Color error = Color(0xFFFF6B6B);         // Red
  static const Color background = Color(0xFFF8F4FF);    // Soft lavender white
  static const Color cardColor = Colors.white;
  static const Color textDark = Color(0xFF2D2D2D);
  static const Color textLight = Color(0xFF6B6B6B);
}

class AppSizes {
  AppSizes._();

  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  static const double radiusS = 8.0;
  static const double radiusM = 16.0;
  static const double radiusL = 24.0;
  static const double radiusXL = 32.0;

  static const double buddySize = 140.0;
  static const double buttonHeight = 56.0;
}

class AppStrings {
  AppStrings._();

  static const String appTitle = 'Peblo Story Buddy';
  static const String readButton = '📖  Read Me a Story!';
  static const String loadingText = 'Getting the story ready...';
  static const String playingText = '🎙️  Listening to the story...';
  static const String quizTitle = '🧠  Quick Quiz!';
  static const String successMessage = '🎉  Amazing! You got it right!';
  static const String wrongMessage = '😊  Not quite! Try again!';
  static const String errorTitle = 'Oops!';
  static const String retryButton = '🔄  Try Again';
  static const String resetButton = '🏠  Start Over';

  static const String storyText =
      '"Once upon a time, a clever little robot named Pip '
      'lost his shiny blue gear in the Whispering Woods. '
      'Pip searched high and low, asking the friendly animals for help. '
      'Finally, a wise old owl spotted the gear glinting in the moonlight, '
      'and Pip was reunited with his favourite blue gear once more!"';
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
    letterSpacing: 0.5,
  );

  static const TextStyle storyText = TextStyle(
    fontSize: 16,
    height: 1.7,
    color: AppColors.textDark,
    fontStyle: FontStyle.italic,
  );

  static const TextStyle questionText = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
    height: 1.4,
  );

  static const TextStyle optionText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  static const TextStyle statusText = TextStyle(
    fontSize: 14,
    color: AppColors.textLight,
    fontWeight: FontWeight.w500,
  );
}