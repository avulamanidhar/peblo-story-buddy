// lib/widgets/buddy_widget.dart
// The cute AI buddy character displayed at the top.
// Changes appearance based on app state.
// Uses const constructor — zero unnecessary rebuilds.

import 'package:flutter/material.dart';
import '../models/story_state.dart';
import '../utils/app_constants.dart';

class BuddyWidget extends StatefulWidget {
  final StoryStatus status;

  const BuddyWidget({
    super.key,
    required this.status,
  });

  @override
  State<BuddyWidget> createState() => _BuddyWidgetState();
}

class _BuddyWidgetState extends State<BuddyWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    // Subtle bounce animation — lightweight, runs on GPU
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(
        parent: _bounceController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    // Always dispose animation controllers — prevents memory leaks
    _bounceController.dispose();
    super.dispose();
  }

  // Returns emoji based on current app state
  String get _buddyEmoji {
    switch (widget.status) {
      case StoryStatus.idle:
        return '🤖';
      case StoryStatus.loading:
        return '⏳';
      case StoryStatus.playing:
        return '🎙️';
      case StoryStatus.quizVisible:
        return '🧐';
      case StoryStatus.success:
        return '🥳';
      case StoryStatus.error:
        return '😟';
    }
  }

  // Returns background color based on state
  Color get _buddyColor {
    switch (widget.status) {
      case StoryStatus.success:
        return AppColors.success.withOpacity(0.2);
      case StoryStatus.error:
        return AppColors.error.withOpacity(0.2);
      case StoryStatus.playing:
        return AppColors.primary.withOpacity(0.2);
      default:
        return AppColors.accent.withOpacity(0.2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -_bounceAnimation.value),
          child: child,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        width: AppSizes.buddySize,
        height: AppSizes.buddySize,
        decoration: BoxDecoration(
          color: _buddyColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            _buddyEmoji,
            style: const TextStyle(fontSize: 64),
          ),
        ),
      ),
    );
  }
}