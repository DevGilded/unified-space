import 'dart:async';
import 'package:flutter/material.dart';

class TimerProvider extends ChangeNotifier {
  int _initialSeconds = 25 * 60; // Default 25 minutes
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  bool _hasFinished = false;
  Timer? _timer;

  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  bool get hasFinished => _hasFinished;

  String get formattedTime {
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void setTimer(int minutes) {
    pauseTimer();
    _initialSeconds = minutes * 60;
    _remainingSeconds = _initialSeconds;
    _hasFinished = false;
    notifyListeners();
  }

  void startTimer() {
    if (_isRunning || _remainingSeconds == 0) return;
    _isRunning = true;
    _hasFinished = false;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _hasFinished = true;
        pauseTimer(); // Timer finished
      }
    });
  }

  void pauseTimer() {
    _isRunning = false;
    _timer?.cancel();
    notifyListeners();
  }

  void resetTimer() {
    pauseTimer();
    _remainingSeconds = _initialSeconds;
    _hasFinished = false;
    notifyListeners();
  }

  void clearNotification() {
    _hasFinished = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
