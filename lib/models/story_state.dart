// lib/models/story_state.dart
// Defines every possible state the app can be in.
// All UI behavior is driven by this state machine.
// This is the single source of truth for the entire app.

enum StoryStatus {
  idle,        // App just opened, nothing happening
  loading,     // TTS is being prepared
  playing,     // TTS is actively reading the story
  quizVisible, // Narration finished, quiz is shown
  success,     // User answered correctly
  error,       // TTS failed or something went wrong
}

class StoryState {
  final StoryStatus status;
  final String? errorMessage;
  final String? selectedAnswer;
  final bool isCorrect;

  const StoryState({
    this.status = StoryStatus.idle,
    this.errorMessage,
    this.selectedAnswer,
    this.isCorrect = false,
  });

  // copyWith lets us update only specific fields
  // and keep the rest unchanged — avoids unnecessary rebuilds
  StoryState copyWith({
    StoryStatus? status,
    String? errorMessage,
    String? selectedAnswer,
    bool? isCorrect,
  }) {
    return StoryState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
    );
  }

  // Convenience getters — keeps UI code clean and readable
  bool get isIdle => status == StoryStatus.idle;
  bool get isLoading => status == StoryStatus.loading;
  bool get isPlaying => status == StoryStatus.playing;
  bool get isQuizVisible => status == StoryStatus.quizVisible;
  bool get isSuccess => status == StoryStatus.success;
  bool get isError => status == StoryStatus.error;
}