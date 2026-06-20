// lib/widgets/action_button.dart
// The main CTA button — changes label and behavior based on state.
// Extracted as its own widget to minimize rebuilds.

import 'package:flutter/material.dart';
import '../models/story_state.dart';
import '../utils/app_constants.dart';
import '../utils/haptic_helper.dart';

class ActionButton extends StatelessWidget {
  final StoryState state;
  final VoidCallback onReadStory;
  final VoidCallback onRetry;
  final VoidCallback onReset;

  const ActionButton({
    super.key,
    required this.state,
    required this.onReadStory,
    required this.onRetry,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    // Hide button when quiz is visible or success
    if (state.isQuizVisible || state.isSuccess) {
      return _buildResetButton();
    }

    if (state.isError) {
      return Column(
        children: [
          _buildRetryButton(),
          const SizedBox(height: AppSizes.paddingS),
          _buildResetButton(),
        ],
      );
    }

    return _buildReadButton();
  }

  Widget _buildReadButton() {
    final isLoading = state.isLoading;
    final isPlaying = state.isPlaying;
    final isDisabled = isLoading || isPlaying;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      height: AppSizes.buttonHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDisabled
              ? [AppColors.primaryLight, AppColors.primaryLight]
              : [AppColors.primary, AppColors.secondary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: isDisabled
            ? []
            : [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          onTap: isDisabled
              ? null
              : () async {
                  await HapticHelper.buttonTap();
                  onReadStory();
                },
          child: Center(
            child: isLoading
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Preparing...',
                        style: AppTextStyles.buttonText,
                      ),
                    ],
                  )
                : Text(
                    isPlaying ? '🎙️  Playing...' : AppStrings.readButton,
                    style: AppTextStyles.buttonText,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildRetryButton() {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: ElevatedButton(
        onPressed: () async {
          await HapticHelper.buttonTap();
          onRetry();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
          ),
        ),
        child: const Text(
          AppStrings.retryButton,
          style: AppTextStyles.buttonText,
        ),
      ),
    );
  }

  Widget _buildResetButton() {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: OutlinedButton(
        onPressed: () async {
          await HapticHelper.buttonTap();
          onReset();
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.primary, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
          ),
        ),
        child: const Text(
          AppStrings.resetButton,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}