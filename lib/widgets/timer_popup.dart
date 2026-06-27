import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unified_space/provider/timer_provider.dart';
import 'package:unified_space/pages/home_page.dart'; // To access your GlassyCard

class TimerPopup extends StatelessWidget {
  const TimerPopup({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final timerProvider = context.watch<TimerProvider>();

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: GlassyCard(
        isDark: isDark,
        borderRadius: 32,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.timer_rounded,
                size: 40,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Focus Timer",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // Timer Display
            Text(
              timerProvider.formattedTime,
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w200,
                letterSpacing: -2,
              ),
            ),
            const SizedBox(height: 16),

            // Time preset buttons
            if (!timerProvider.isRunning)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TimeChip(
                    label: "5m",
                    onTap: () => timerProvider.setTimer(5),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _TimeChip(
                    label: "15m",
                    onTap: () => timerProvider.setTimer(15),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _TimeChip(
                    label: "25m",
                    onTap: () => timerProvider.setTimer(25),
                    isDark: isDark,
                  ),
                ],
              ),
            const SizedBox(height: 24),

            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: timerProvider.resetTimer,
                  icon: const Icon(Icons.refresh_rounded),
                  color: isDark ? Colors.white70 : Colors.black87,
                  tooltip: "Reset",
                ),
                ElevatedButton.icon(
                  onPressed: timerProvider.isRunning
                      ? timerProvider.pauseTimer
                      : timerProvider.startTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: timerProvider.isRunning
                        ? Colors.orange
                        : Colors.redAccent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(
                    timerProvider.isRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    timerProvider.isRunning ? "Pause" : "Start",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Small helper widget for preset times
class _TimeChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _TimeChip({
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? Colors.white12 : Colors.black12,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
