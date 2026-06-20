// lib/widgets/story_card.dart
// Displays the story text with a beautiful card UI.
// Shows different states: idle, loading, playing, error.

import 'package:flutter/material.dart';
import '../models/story_state.dart';
import '../utils/app_constants.dart';

class StoryCard extends StatelessWidget {
  final StoryState state;

  const StoryCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.primaryLight.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: const Text(
                  '✨ Story Time',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingM),

          // Story text
          Text(
            AppStrings.storyText,
            style: AppTextStyles.storyText,
          ),
          const SizedBox(height: AppSizes.paddingM),

          // Status indicator
          _buildStatusIndicator(),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator() {
    if (state.isIdle) return const SizedBox.shrink();

    if (state.isLoading) {
      return Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSizes.paddingS),
          Text(
            AppStrings.loadingText,
            style: AppTextStyles.statusText,
          ),
        ],
      );
    }

    if (state.isPlaying) {
      return Row(
        children: [
          const _PulsingDot(),
          const SizedBox(width: AppSizes.paddingS),
          Text(
            AppStrings.playingText,
            style: AppTextStyles.statusText,
          ),
        ],
      );
    }

    if (state.isError) {
      return Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: 16,
          ),
          const SizedBox(width: AppSizes.paddingS),
          Expanded(
            child: Text(
              state.errorMessage ?? 'Something went wrong.',
              style: AppTextStyles.statusText.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

// Small animated pulsing dot — shows TTS is active
// Separated into its own widget for performance
class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}