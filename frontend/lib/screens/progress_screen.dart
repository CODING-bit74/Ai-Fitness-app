import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'history_screen.dart';
import '../widgets/progress/progress_header.dart';
import '../widgets/progress/level_xp_card.dart';
import '../widgets/progress/weight_journey_chart.dart';
import '../widgets/progress/badges_section.dart';
import '../widgets/progress/workout_history_list.dart';
import '../widgets/progress/analytics_grid.dart';
import '../widgets/progress/streak_calendar.dart';
import '../widgets/progress/ai_insight_card.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  Map<String, dynamic>? _progressData;
  bool _isLoading = true;
  String? _error;
  int _selectedDays = 7;
  String _selectedPeriodLabel = 'Last 7 Days';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.getProgressData(days: _selectedDays);
      if (mounted) {
        setState(() {
          _progressData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _onPeriodChanged(int days) {
    setState(() {
      _selectedDays = days;
      switch (days) {
        case 7:
          _selectedPeriodLabel = 'Last 7 Days';
          break;
        case 30:
          _selectedPeriodLabel = 'Last 30 Days';
          break;
        case 90:
          _selectedPeriodLabel = 'Last 3 Months';
          break;
      }
    });
    _loadData();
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
          child: Text(
            'Error: $_error',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: const Color(0xFFFF8C00),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
            child: Column(
              children: [
                ProgressHeader(userName: _progressData?['name'] ?? 'User'),
                const SizedBox(height: 32),
                LevelXpCard(
                  level: _progressData?['level'] ?? 1,
                  currentXp: _progressData?['xp'] ?? 0,
                  maxXp: _progressData?['xp_to_next'] ?? 1000,
                ),
                const SizedBox(height: 32),
                StreakCalendar(
                  streakDays: List<String>.from(
                    _progressData?['streak_history'] ?? [],
                  ),
                ),
                const SizedBox(height: 32),
                AnalyticsGrid(analytics: _progressData?['analytics'] ?? {}),
                const SizedBox(height: 32),
                AiInsightCard(
                  insight:
                      _progressData?['ai_insight'] ??
                      'Keep going! You are doing great.',
                  userName: _progressData?['name'] ?? 'User',
                ),
                const SizedBox(height: 32),
                WeightJourneyChart(
                  history: _progressData?['weight_history'] ?? [],
                  selectedPeriod: _selectedPeriodLabel,
                  onPeriodChanged: _onPeriodChanged,
                ),
                const SizedBox(height: 32),
                BadgesSection(badges: _progressData?['badges'] ?? []),
                const SizedBox(height: 32),
                WorkoutHistoryList(
                  history: _progressData?['recent_activity'] ?? [],
                  onViewAll: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(),
                      ),
                    );
                  },
                  onItemTap: (workout) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
