// lib/services/tts_service.dart
// Wraps flutter_tts package into a clean, reusable service.
// All TTS logic lives here — UI never touches flutter_tts directly.

import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  // Callbacks — set by the provider to react to TTS events
  Function()? onStart;
  Function()? onComplete;
  Function(String error)? onError;

  // Initialize TTS engine with child-friendly voice settings
  Future<void> initialize() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45); // Slightly slow — easy for children
    await _tts.setVolume(1.0);      // Full volume
    await _tts.setPitch(1.1);       // Slightly high pitch — friendly tone

    // Wire up event handlers
    _tts.setStartHandler(() {
      onStart?.call();
    });

    _tts.setCompletionHandler(() {
      onComplete?.call();
    });

    _tts.setErrorHandler((message) {
      onError?.call(message.toString());
    });
  }

  // Speak the given text
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  // Stop any ongoing speech
  Future<void> stop() async {
    await _tts.stop();
  }

  // Release TTS resources when no longer needed
  Future<void> dispose() async {
    await _tts.stop();
  }
}