import 'package:flutter/material.dart';

class WeightJourneyChart extends StatelessWidget {
  final List<dynamic> history;
  final String selectedPeriod;
  final Function(int) onPeriodChanged;

  const WeightJourneyChart({
    super.key,
    required this.history,
    required this.selectedPeriod,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final currentWeight = history.isNotEmpty ? history.last['weight'] : 0.0;
    final firstWeight = history.isNotEmpty
        ? history.first['weight']
        : currentWeight;
    final difference = (currentWeight - firstWeight).toDouble();
    final indicatorColor = (difference <= 0) ? Colors.green : Colors.red;
    final diffText = (difference <= 0)
        ? '${difference.abs().toStringAsFixed(1)} kg'
        : '+${difference.toStringAsFixed(1)} kg';

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Weight Journey',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            PopupMenuButton<int>(
              initialValue: _getDaysFromPeriod(selectedPeriod),
              onSelected: onPeriodChanged,
              color: const Color(0xFF1A1A1A),
              offset: const Offset(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Text(
                    selectedPeriod,
                    style: const TextStyle(
                      color: Color(0xFFFF8C00),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: const Color(0xFFFF8C00).withOpacity(0.5),
                  ),
                ],
              ),
              itemBuilder: (context) => [
                _buildMenuItem(7, 'Last 7 Days'),
                _buildMenuItem(30, 'Last 30 Days'),
                _buildMenuItem(90, 'Last 3 Months'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF131313),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$currentWeight',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'kg',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$diffText this period',
                    style: TextStyle(
                      color: indicatorColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 80,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (index) {
                    // Fill from the right: last item in history is at the far right
                    int historyIndex = index - (7 - history.length);

                    if (historyIndex < 0) {
                      // Placeholder bar for future/missing data
                      return _buildBar(0.1, false, isPlaceholder: true);
                    }

                    final w = history[historyIndex];
                    final weightValue = (w['weight'] as num).toDouble();

                    // Relative scaling logic
                    double minW = history
                        .map((e) => (e['weight'] as num).toDouble())
                        .reduce((a, b) => a < b ? a : b);
                    double maxW = history
                        .map((e) => (e['weight'] as num).toDouble())
                        .reduce((a, b) => a > b ? a : b);

                    double range = maxW - minW;
                    double factor;
                    if (range == 0) {
                      factor = 0.5; // Default middle height if all weights same
                    } else {
                      // Scale between 0.3 and 1.0 based on the range
                      factor = 0.3 + 0.7 * ((weightValue - minW) / range);
                    }

                    return _buildBar(
                      factor,
                      historyIndex == history.length - 1,
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBar(
    double heightFactor,
    bool isRecent, {
    bool isPlaceholder = false,
  }) {
    return Container(
      width: 35,
      decoration: BoxDecoration(
        color: isPlaceholder
            ? Colors.white.withOpacity(0.02)
            : (isRecent ? const Color(0xFFFF8C00) : const Color(0xFF2A1F14)),
        borderRadius: BorderRadius.circular(5),
      ),
      child: FractionallySizedBox(
        heightFactor: heightFactor,
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            color: isPlaceholder
                ? Colors.white.withOpacity(0.02)
                : (isRecent
                      ? const Color(0xFFFF8C00)
                      : const Color(0xFF4A2F1F)),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<int> _buildMenuItem(int value, String label) {
    return PopupMenuItem<int>(
      value: value,
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
    );
  }

  int _getDaysFromPeriod(String period) {
    switch (period) {
      case 'Last 7 Days':
        return 7;
      case 'Last 30 Days':
        return 30;
      case 'Last 3 Months':
        return 90;
      default:
        return 7;
    }
  }
}
