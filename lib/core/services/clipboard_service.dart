import 'dart:async';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';

class ClipboardService {
  static final ClipboardService _instance = ClipboardService._internal();
  factory ClipboardService() => _instance;
  ClipboardService._internal();

  Timer? _clipboardTimer;
  final StreamController<int> _countdownController = StreamController<int>.broadcast();
  
  Stream<int> get countdownStream => _countdownController.stream;

  /// Copy text to clipboard with auto-clear
  Future<void> copyToClipboard(String text, {int clearAfterSeconds = AppConstants.clipboardClearSeconds}) async {
    // Cancel any existing timer
    _clipboardTimer?.cancel();

    // Copy to clipboard
    await Clipboard.setData(ClipboardData(text: text));

    // Start countdown
    int remaining = clearAfterSeconds;
    _countdownController.add(remaining);

    _clipboardTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remaining--;
      _countdownController.add(remaining);

      if (remaining <= 0) {
        timer.cancel();
        _clearClipboard();
        _countdownController.add(0);
      }
    });
  }

  /// Clear clipboard immediately
  Future<void> _clearClipboard() async {
    await Clipboard.setData(const ClipboardData(text: ''));
  }

  /// Cancel clipboard clear timer
  void cancelTimer() {
    _clipboardTimer?.cancel();
    _countdownController.add(0);
  }

  /// Dispose the service
  void dispose() {
    _clipboardTimer?.cancel();
    _countdownController.close();
  }
}
