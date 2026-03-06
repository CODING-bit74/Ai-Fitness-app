import 'package:flutter/material.dart';
import '../widgets/workout/workout_header.dart';
import '../widgets/workout/current_plan_card.dart';
import '../widgets/workout/ai_recommendation_card.dart';
import '../widgets/workout/exercise_library_grid.dart';
import '../widgets/workout/recent_history_list.dart';
import 'workout/daily_summary_screen.dart';
import 'workout/workout_session_screen.dart';
import 'custom_plan_screen.dart';
import 'workout_generation_screen.dart';
import 'exercise_library_screen.dart';
import '../services/api_service.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  bool _isLoading = true;
  String _error = '';
  Map<String, dynamic>? _screenData;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await ApiService.getWorkoutScreenData();
      if (mounted) {
        setState(() {
          _screenData = data;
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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

    if (_error.isNotEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(_error, style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = '';
                  });
                  _loadData();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final featured = _screenData?['featured_workout'] ?? {};
    final history = _screenData?['recent_history'] ?? [];
    final libraryStats = _screenData?['library_stats'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Stack(
        children: [
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                child: Column(
                  children: [
                    const WorkoutHeader(),
                    const SizedBox(height: 32),
                    CurrentPlanCard(
                      title: featured['title'] ?? 'Training Plan',
                      imageUrl:
                          featured['image_url'] ??
                          'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&q=80&w=1000',
                      progress: (featured['progress'] ?? 0.0).toDouble(),
                      calories: featured['calories'] ?? 0,
                      duration: featured['duration'] ?? '0 mins',
                      onPressed: () {
                        if ((featured['progress'] ?? 0.0) >= 1.0) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const DailySummaryScreen(),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const WorkoutSessionScreen(),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                    AIRecommendationCard(
                      suggestion: _screenData?['recommendation'] ?? '',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const WorkoutGenerationScreen(),
                          ),
                        ).then((_) => _loadData());
                      },
                    ),
                    const SizedBox(height: 32),
                    _buildCustomPlanAction(),
                    const SizedBox(height: 32),
                    ExerciseLibraryGrid(
                      stats: libraryStats,
                      onTap: (category) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ExerciseLibraryScreen(category: category),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    RecentHistoryList(
                      history: history,
                      onTap: (date) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DailySummaryScreen(date: date),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(child: _buildFloatingStartButton()),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingStartButton() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: const Color(0xFFFF8C00),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF8C00).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const WorkoutSessionScreen(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(30),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_arrow, color: Colors.black),
              SizedBox(width: 12),
              Text(
                'START WORKOUT',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomPlanAction() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00F2FF), Color(0xFF0066FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00F2FF).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.black, size: 24),
              SizedBox(width: 12),
              Text(
                'ELITE AI PLANNING',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Need a plan for six-pack abs or a competition? Let AI create one from your scan.',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CustomPlanScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'GET CUSTOM AI PLAN',
                style: TextStyle(
                  color: Color(0xFF00F2FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
