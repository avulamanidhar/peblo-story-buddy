// lib/screens/story_screen.dart
// The main and only screen of the app.
// Assembles all widgets and reacts to state changes.
// Uses ConsumerStatefulWidget for Riverpod + AnimationController combo.

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/story_state.dart';
import '../providers/story_provider.dart';
import '../utils/app_constants.dart';
import '../widgets/action_button.dart';
import '../widgets/buddy_widget.dart';
import '../widgets/quiz_widget.dart';
import '../widgets/story_card.dart';

class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key});

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    // Confetti controller — plays for 3 seconds on correct answer
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  // Listen to state changes and trigger confetti on success
  void _handleStateChange(StoryState? previous, StoryState next) {
    if (previous?.status != StoryStatus.success &&
        next.status == StoryStatus.success) {
      _confettiController.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(storyProvider);
    final notifier = ref.read(storyProvider.notifier);
    final quizAsync = ref.watch(quizProvider);

    // Listen for success state to trigger confetti
    ref.listen<StoryState>(storyProvider, _handleStateChange);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Main scrollable content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: AppSizes.paddingL),

                  // App title
                  Text(
                    AppStrings.appTitle,
                    style: AppTextStyles.heading.copyWith(
                      color: AppColors.primary,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingS),

                  Text(
                    'Your AI Reading Companion',
                    style: AppTextStyles.statusText,
                  ),
                  const SizedBox(height: AppSizes.paddingXL),

                  // Buddy character
                  BuddyWidget(status: state.status),
                  const SizedBox(height: AppSizes.paddingXL),

                  // Story card
                  StoryCard(state: state),
                  const SizedBox(height: AppSizes.paddingL),

                  // Action button
                  ActionButton(
                    state: state,
                    onReadStory: notifier.readStory,
                    onRetry: notifier.retry,
                    onReset: notifier.reset,
                  ),
                  const SizedBox(height: AppSizes.paddingL),

                  // Quiz — revealed with animation after narration
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.3),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: (state.isQuizVisible || state.isSuccess)
                        ? quizAsync.when(
                            data: (quiz) => QuizWidget(
                              key: const ValueKey('quiz'),
                              quiz: quiz,
                              state: state,
                              onAnswerSelected: (answer) {
                                notifier.selectAnswer(answer, quiz.answer);
                              },
                            ),
                            loading: () => const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                            error: (e, _) => Text(
                              'Could not load quiz.',
                              style: AppTextStyles.statusText,
                            ),
                          )
                        : const SizedBox.shrink(key: ValueKey('empty')),
                  ),

                  const SizedBox(height: AppSizes.paddingXL),
                ],
              ),
            ),
          ),

          // Confetti overlay — sits on top of everything
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primary,
                AppColors.secondary,
                AppColors.accent,
                AppColors.success,
              ],
              numberOfParticles: 30,
              // 30 particles — lightweight for 3GB RAM devices
              maxBlastForce: 20,
              minBlastForce: 8,
              emissionFrequency: 0.05,
            ),
          ),
        ],
      ),
    );
  }
}