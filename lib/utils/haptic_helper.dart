// lib/utils/haptic_helper.dart
// Centralizes haptic feedback calls.
// Keeps UI widgets clean — they just call HapticHelper.wrongAnswer()

import 'package:flutter/services.dart';

class HapticHelper {
  HapticHelper._();

  // Called on wrong answer — medium impact feel
  static Future<void> wrongAnswer() async {
    await HapticFeedback.mediumImpact();
  }

  // Called on correct answer — light success feel
  static Future<void> correctAnswer() async {
    await HapticFeedback.lightImpact();
  }

  // Called on button tap
  static Future<void> buttonTap() async {
    await HapticFeedback.selectionClick();
  }
}