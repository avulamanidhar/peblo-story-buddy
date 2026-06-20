// lib/widgets/quiz_widget.dart
// Fully data-driven quiz renderer.
// Reads options dynamically from QuizModel — supports 3, 4, or 5 options.
// Handles shake animation on wrong answer.

import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import '../models/story_state.dart';
import '../utils/app_constants.dart';
import '../utils/haptic_helper.dart';

class QuizWidget extends StatefulWidget {
  final QuizModel quiz;
  final StoryState state;
  final Function(String answer) onAnswerSelected;

  const QuizWidget({
    super.key,
    required this.quiz,
    required this.state,
    required this.onAnswerSelected,
  });

  @override
  State<QuizWidget> createState() => _QuizWidgetState();
}

class _QuizWidgetState extends State<QuizWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    // Shake animation for wrong answers
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _shakeController,
        curve: Curves.elasticIn,
      ),
    );
  }

  @override
  void didUpdateWidget(QuizWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger shake when a wrong answer is selected
    final justAnsweredWrong =
        widget.state.selectedAnswer != null &&
        !widget.state.isCorrect &&
        widget.state.selectedAnswer != oldWidget.state.selectedAnswer;

    if (justAnsweredWrong) {
      _triggerShake();
    }
  }

  void _triggerShake() async {
    await HapticHelper.wrongAnswer();
    _shakeController.forward(from: 0);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  // Determines the color of each option button
  Color _getOptionColor(String option) {
    // No answer selected yet
    if (widget.state.selectedAnswer == null) {
      return AppColors.primary;
    }

    // This option was selected
    if (option == widget.state.selectedAnswer) {
      return widget.state.isCorrect ? AppColors.success : AppColors.error;
    }

    // Show correct answer in green after wrong selection
    if (option == widget.quiz.answer && !widget.state.isCorrect) {
      return AppColors.success.withOpacity(0.6);
    }

    return AppColors.primary.withOpacity(0.4);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        // Shake offset calculation
        final shakeOffset = _shakeController.isAnimating
            ? 8 * (0.5 - (_shakeAnimation.value - 0.5).abs()) * 2
            : 0.0;

        return Transform.translate(
          offset: Offset(shakeOffset * 6 *
              (_shakeAnimation.value < 0.5 ? 1 : -1), 0),
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSizes.paddingL),
        decoration: BoxDecoration(
          color: AppColors.cardColor,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.2),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: AppColors.accent.withOpacity(0.4),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quiz header
            Text(
              AppStrings.quizTitle,
              style: AppTextStyles.heading.copyWith(
                fontSize: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSizes.paddingM),

            // Question text — loaded from JSON
            Text(
              widget.quiz.question,
              style: AppTextStyles.questionText,
            ),
            const SizedBox(height: AppSizes.paddingL),

            // Options — dynamically generated from JSON list
            // Works for 3, 4, or 5 options without any code change
            ...widget.quiz.options.map((option) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.paddingS),
                child: _OptionButton(
                  option: option,
                  color: _getOptionColor(option),
                  isDisabled: widget.state.selectedAnswer != null,
                  onTap: () async {
                    if (widget.state.selectedAnswer != null) return;
                    await HapticHelper.buttonTap();
                    widget.onAnswerSelected(option);
                  },
                ),
              );
            }),

            // Feedback message
            if (widget.state.selectedAnswer != null)
              _buildFeedback(),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedback() {
    return AnimatedOpacity(
      opacity: widget.state.selectedAnswer != null ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSizes.paddingM),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.paddingM),
          decoration: BoxDecoration(
            color: widget.state.isCorrect
                ? AppColors.success.withOpacity(0.1)
                : AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
          ),
          child: Text(
            widget.state.isCorrect
                ? AppStrings.successMessage
                : AppStrings.wrongMessage,
            style: AppTextStyles.optionText.copyWith(
              color: widget.state.isCorrect
                  ? AppColors.success
                  : AppColors.error,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

// Individual option button — extracted for performance
// Rebuilds independently from the rest of the quiz
class _OptionButton extends StatelessWidget {
  final String option;
  final Color color;
  final bool isDisabled;
  final VoidCallback onTap;

  const _OptionButton({
    required this.option,
    required this.color,
    required this.isDisabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      height: AppSizes.buttonHeight,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          onTap: isDisabled ? null : onTap,
          child: Center(
            child: Text(
              option,
              style: AppTextStyles.optionText.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}