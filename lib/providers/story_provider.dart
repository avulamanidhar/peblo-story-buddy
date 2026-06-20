// lib/providers/story_provider.dart
// The brain of the entire app.
// Controls the state machine and coordinates TTS + Quiz loading.

import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/story_state.dart';
import '../models/quiz_model.dart';
import '../services/tts_service.dart';

// The story text — single source of truth
const String kStoryText =
    'Once upon a time, a clever little robot named Pip '
    'lost his shiny blue gear in the Whispering Woods. '
    'Pip searched high and low, asking the friendly animals for help. '
    'Finally, a wise old owl spotted the gear glinting in the moonlight, '
    'and Pip was reunited with his favourite blue gear once more!';

// ── Providers ────────────────────────────────────────────────────────────────

// Provides the TtsService singleton — created once, reused everywhere
final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  // Dispose TTS when provider is destroyed
  ref.onDispose(() => service.dispose());
  return service;
});

// Loads quiz JSON from assets — cached automatically by Riverpod
// FutureProvider runs once and caches the result
final quizProvider = FutureProvider<QuizModel>((ref) async {
  final String jsonString = await rootBundle.loadString('assets/data/quiz.json');
  final Map<String, dynamic> jsonMap = json.decode(jsonString);
  return QuizModel.fromJson(jsonMap);
});

// Main state machine provider
// StateNotifierProvider gives us both state reading and mutation
final storyProvider = StateNotifierProvider<StoryNotifier, StoryState>((ref) {
  return StoryNotifier(ref);
});

// ── StateNotifier ─────────────────────────────────────────────────────────────

class StoryNotifier extends StateNotifier<StoryState> {
  final Ref _ref;

  StoryNotifier(this._ref) : super(const StoryState());

  // Called when user taps "Read Me a Story"
  Future<void> readStory() async {
    // Prevent double-tap if already loading or playing
    if (state.isLoading || state.isPlaying) return;

    // Transition: Idle → Loading
    state = state.copyWith(
      status: StoryStatus.loading,
      errorMessage: null,
    );

    try {
      final ttsService = _ref.read(ttsServiceProvider);

      // Wire up TTS callbacks before speaking
      ttsService.onStart = _onTtsStart;
      ttsService.onComplete = _onTtsComplete;
      ttsService.onError = _onTtsError;

      await ttsService.initialize();

      // Transition: Loading → Playing (happens via onStart callback)
      await ttsService.speak(kStoryText);

    } catch (e) {
      // Any unexpected error → Error state
      _onTtsError(e.toString());
    }
  }

  // TTS started successfully
  void _onTtsStart() {
    // Transition: Loading → Playing
    state = state.copyWith(status: StoryStatus.playing);
  }

  // TTS finished reading
  void _onTtsComplete() {
    // Transition: Playing → QuizVisible
    state = state.copyWith(status: StoryStatus.quizVisible);
  }

  // TTS encountered an error
  void _onTtsError(String message) {
    // Transition: Any → Error
    state = state.copyWith(
      status: StoryStatus.error,
      errorMessage: 'Could not play the story. Please try again!',
    );
  }

  // Called when user selects a quiz answer
  void selectAnswer(String selected, String correctAnswer) {
    final isCorrect = selected == correctAnswer;

    state = state.copyWith(
      selectedAnswer: selected,
      isCorrect: isCorrect,
      // Correct → Success | Wrong → stay QuizVisible (shake handled in UI)
      status: isCorrect ? StoryStatus.success : StoryStatus.quizVisible,
    );
  }

  // Reset everything back to Idle
  void reset() {
    final ttsService = _ref.read(ttsServiceProvider);
    ttsService.stop();
    state = const StoryState();
  }

  // Retry after error
  void retry() {
    state = const StoryState();
    readStory();
  }
}