import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class DailySummaryScreen extends StatefulWidget {
  final String? date;
  const DailySummaryScreen({super.key, this.date});

  @override
  State<DailySummaryScreen> createState() => _DailySummaryScreenState();
}

class _DailySummaryScreenState extends State<DailySummaryScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _summaryData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    try {
      if (widget.date != null) {
        final historyResponse = await ApiService.getDailyHistory();
        final history = historyResponse['history'] as List;
        final dayData = history.firstWhere(
          (item) => item['date'] == widget.date,
          orElse: () => null,
        );

        if (dayData != null) {
          setState(() {
            _summaryData = {
              'daily_stats': {
                'calories': dayData['calories_burned'],
                'steps': dayData['steps'],
                'heart_rate': dayData['heart_rate'] ?? 72,
                'duration': "${dayData['duration_minutes']} mins",
              },
              'diet_stats': {
                'consumed': dayData['calories_consumed'],
                'goal': dayData['diet_plan']?['total_calories'] ?? 2000,
              },
              'featured_workout': {
                'title': dayData['workout_completed']
                    ? "Daily Workout"
                    : "Rest Day",
                'exercises': dayData['exercises'],
                'duration': "${dayData['duration_minutes']} mins",
              },
            };
            _isLoading = false;
          });
          return;
        }
      }

      final data = await ApiService.getHomeData();
      setState(() {
        _summaryData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0D0D),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        body: Center(
          child: Text(_error!, style: const TextStyle(color: Colors.red)),
        ),
      );
    }

    final stats = _summaryData?['daily_stats'] ?? {};
    final diet = _summaryData?['diet_stats'] ?? {};
    final featured = _summaryData?['featured_workout'] ?? {};

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "DAILY SUMMARY",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("WORKOUT"),
              _buildWorkoutSection(featured),
              const SizedBox(height: 16),
              if (featured['exercises'] != null &&
                  (featured['exercises'] as List).isNotEmpty)
                _buildExercisesSummary(featured['exercises'] as List),
              const SizedBox(height: 32),
              _buildSectionTitle("ACTIVITY STATS"),
              _buildActivityGrid(stats),
              const SizedBox(height: 32),
              _buildSectionTitle("NUTRITION"),
              _buildNutritionSection(diet),
              const SizedBox(height: 32),
              if (stats['steps'] == 0 && stats['calories'] == 0)
                _buildDataTip(),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8C00),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    "DONE",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFFFF8C00),
          fontSize: 14,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildWorkoutSection(Map<String, dynamic> workout) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8C00).withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.fitness_center,
              color: Color(0xFFFF8C00),
              size: 24,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout['title'] ?? 'Full Body Workout',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Completed today",
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExercisesSummary(List exercises) {
    return Column(
      children: exercises.map((ex) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A).withOpacity(0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex['name'] ?? 'Exercise',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${ex['sets']} sets × ${ex['reps']} reps",
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF8C00).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "${ex['calories_estimate'] ?? 0} kcal",
                  style: const TextStyle(
                    color: Color(0xFFFF8C00),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActivityGrid(Map<String, dynamic> stats) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          "Calories",
          "${stats['calories'] ?? 0} kcal",
          Icons.local_fire_department,
        ),
        _buildStatCard(
          "Steps",
          "${stats['steps'] ?? 0}",
          Icons.directions_walk,
        ),
        _buildStatCard(
          "Heart Rate",
          "${stats['heart_rate'] ?? 0} bpm",
          Icons.favorite,
        ),
        _buildStatCard("Duration", featuredDuration, Icons.timer),
      ],
    );
  }

  String get featuredDuration =>
      _summaryData?['featured_workout']?['duration'] ?? '0 mins';

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFFF8C00), size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionSection(Map<String, dynamic> diet) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Calories Consumed",
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                "${diet['consumed'] ?? 0} / ${diet['goal'] ?? 2000} kcal",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (diet['consumed'] ?? 0) / (diet['goal'] ?? 2000),
              backgroundColor: Colors.white10,
              color: const Color(0xFFFF8C00),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataTip() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFF8C00).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFF8C00).withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Color(0xFFFF8C00), size: 24),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              "Tip: Steps and Heart Rate are synced from your phone's Health app. Nutrition data comes from scanning your meals.",
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
