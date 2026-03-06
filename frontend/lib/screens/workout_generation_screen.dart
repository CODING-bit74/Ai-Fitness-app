import 'package:flutter/material.dart';
import 'dart:convert';
import '../../services/api_service.dart';
import 'home_screen.dart';
import '../../utils/credit_handler.dart';

class WorkoutGenerationScreen extends StatefulWidget {
  const WorkoutGenerationScreen({super.key});

  @override
  State<WorkoutGenerationScreen> createState() =>
      _WorkoutGenerationScreenState();
}

class _WorkoutGenerationScreenState extends State<WorkoutGenerationScreen> {
  // Selections
  String _selectedGoal = 'Build Muscle';
  final List<String> _selectedFocus = ['Legs'];
  double _duration = 45.0;
  String _selectedDifficulty = 'Intermediate';

  bool _isGenerating = false;
  bool _showPreview = false;
  bool _isLoadingProfile = true;
  Map<String, dynamic>? _generatedWorkout;
  List<dynamic> _parsedExercises = [];

  final List<String> _goals = [
    'Lose Weight',
    'Build Muscle',
    'Stay Fit',
    'Strength',
  ];

  final List<String> _focusAreas = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Full Body',
  ];

  final List<String> _difficulties = ['Beginner', 'Intermediate', 'Advanced'];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await ApiService.getProfile();
      if (mounted) {
        setState(() {
          // If the profile has a primary_goal, attempt to select it.
          // Handle 'Lose Fat' mapping to 'Lose Weight' if needed, or explicitly add it to the list.
          final pGoal = profile['primary_goal'];
          if (pGoal != null) {
            if (_goals.contains(pGoal)) {
              _selectedGoal = pGoal;
            } else if (pGoal == 'Lose Fat') {
              _selectedGoal = 'Lose Weight';
            }
          }
        });
      }
    } catch (e) {
      debugPrint('Failed to load profile for generation: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingProfile = false);
      }
    }
  }

  Future<void> _handleGenerateWorkout() async {
    setState(() {
      _isGenerating = true;
      _showPreview = false;
      _generatedWorkout = null;
      _parsedExercises = [];
    });

    try {
      final response = await ApiService.generateWorkoutPlan(
        'Goal: $_selectedGoal, Target Focus: ${_selectedFocus.join(", ")}, Difficulty: $_selectedDifficulty',
        'Feeling motivated and ready to push harder.',
      );

      if (mounted) {
        setState(() {
          _isGenerating = false;
          _showPreview = true;
          _generatedWorkout = response['workout'];

          // Parse exercises if available
          if (_generatedWorkout != null &&
              _generatedWorkout!['exercises'] != null) {
            try {
              final rawEx = _generatedWorkout!['exercises'];
              if (rawEx is String) {
                _parsedExercises = jsonDecode(rawEx);
              } else if (rawEx is List) {
                _parsedExercises = rawEx;
              }
            } catch (e) {
              debugPrint('Error parsing exercises: $e');
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isGenerating = false);
        if (!CreditHandler.handlePotentialCreditError(context, e)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to generate workout: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Workout Generation',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: _isLoadingProfile
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PERSONALIZED BY AI COACH',
                    style: TextStyle(
                      color: Color(0xFFFF8C00),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Goal Selection'),
                  const SizedBox(height: 16),
                  _buildGoalSelection(),
                  const SizedBox(height: 32),

                  _buildSectionTitle('Muscle Focus'),
                  const SizedBox(height: 16),
                  _buildMuscleFocusSelection(),
                  const SizedBox(height: 32),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionTitle('Duration'),
                      Text(
                        '${_duration.toInt()} mins',
                        style: const TextStyle(
                          color: Color(0xFFFF8C00),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildDurationSlider(),
                  const SizedBox(height: 32),

                  _buildSectionTitle('Difficulty'),
                  const SizedBox(height: 16),
                  _buildDifficultySelection(),
                  const SizedBox(height: 48),

                  _buildGenerateButton(),
                  const SizedBox(height: 24),

                  if (_showPreview) _buildPreviewCard(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildGoalSelection() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _goals.map((goal) {
        final isSelected = _selectedGoal == goal;
        return _buildPill(
          text: goal,
          isSelected: isSelected,
          onTap: () => setState(() => _selectedGoal = goal),
        );
      }).toList(),
    );
  }

  Widget _buildMuscleFocusSelection() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _focusAreas.map((focus) {
        final isSelected = _selectedFocus.contains(focus);
        return _buildPill(
          text: focus,
          isSelected: isSelected,
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedFocus.remove(focus);
              } else {
                _selectedFocus.add(focus);
              }
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildDifficultySelection() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Row(
        children: _difficulties.map((difficulty) {
          final isSelected = _selectedDifficulty == difficulty;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedDifficulty = difficulty),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFFF8C00)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  difficulty,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPill({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF8C00) : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[300],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDurationSlider() {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFFFF8C00),
            inactiveTrackColor: const Color(0xFF2A2A2A),
            thumbColor: Colors.white,
            trackHeight: 6.0,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10.0),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20.0),
          ),
          child: Slider(
            value: _duration,
            min: 20,
            max: 60,
            divisions: 8,
            onChanged: (value) => setState(() => _duration = value),
          ),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('20 min', style: TextStyle(color: Colors.grey, fontSize: 12)),
            Text('60 min', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isGenerating ? null : _handleGenerateWorkout,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF8C00),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          elevation: 0,
        ),
        child: _isGenerating
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bolt, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Generate Workout',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildPreviewCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF18181A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedFocus.isNotEmpty
                            ? '${_selectedFocus.join(", ")} Workout'
                            : 'Full Body Workout',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                        maxLines: 1,
                        overflow: TextDirection.ltr == TextDirection.ltr
                            ? TextOverflow.ellipsis
                            : TextOverflow
                                  .clip, // Using manual check to be safe
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Generated Preview',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Estimated Burn',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '~${((_duration / 45) * 420).toInt()} kcal',
                      style: const TextStyle(
                        color: Color(0xFFFF9800),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.white.withOpacity(0.08)),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                if (_parsedExercises.isEmpty) ...[
                  _buildExerciseRow(
                    'Barbell Squats',
                    '4 Sets × 10-12 Reps',
                    Icons.accessibility_new_rounded,
                  ),
                  const SizedBox(height: 20),
                  _buildExerciseRow(
                    'Leg Press',
                    '3 Sets × 15 Reps',
                    Icons.fitness_center_rounded,
                  ),
                ] else ...[
                  for (
                    int i = 0;
                    i <
                        (_parsedExercises.length > 2
                            ? 2
                            : _parsedExercises.length);
                    i++
                  ) ...[
                    _buildExerciseRow(
                      _parsedExercises[i]['name'] ?? 'Exercise',
                      _parsedExercises[i]['sets_reps'] ??
                          '${_parsedExercises[i]['sets']} Sets × ${_parsedExercises[i]['reps']} Reps',
                      Icons.fitness_center_rounded,
                    ),
                    if (i <
                        (_parsedExercises.length > 2
                            ? 1
                            : _parsedExercises.length - 1))
                      const SizedBox(height: 20),
                  ],
                ],
                const SizedBox(height: 28),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF262628),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'More...',
                        style: TextStyle(
                          color: Colors.grey.shade300,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      _parsedExercises.length > 2
                          ? '${_parsedExercises.length - 2} additional exercises...'
                          : 'Full plan ready.',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Container(
              width: double.infinity,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const HomeScreen(initialIndex: 1),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                ),
                child: const Text(
                  'Start Workout',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseRow(String title, String subtitle, IconData icon) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: Colors.black, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle.toUpperCase(),
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.drag_handle_rounded,
            color: Colors.grey.shade600,
            size: 22,
          ),
        ),
      ],
    );
  }
}
