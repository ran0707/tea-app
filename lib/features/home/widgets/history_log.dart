import 'package:flutter/material.dart';

class HistoryLog extends StatelessWidget {
  final List<PredictionLog> logs;
  final bool showDivider;

  const HistoryLog({super.key, required this.logs, this.showDivider = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(logs.length, (i) {
        final log = logs[i];
        return Column(
          children: [
            Row(
              children: [
                Icon(log.icon, color: Colors.black87, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    log.label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ),
                Text(
                  log.date,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                if (log.confidence != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 9),
                    child: Text(
                      '${(log.confidence! * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            if (showDivider && i != logs.length - 1)
              const Divider(height: 14),
          ],
        );
      }),
    );
  }
}

class PredictionLog {
  final String label;
  final String date;
  final IconData icon;
  final double? confidence;

  PredictionLog({required this.label, required this.date, required this.icon, this.confidence});
}
