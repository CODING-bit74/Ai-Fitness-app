import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CoachSelectionScreen extends StatefulWidget {
  final String currentCoachId;
  const CoachSelectionScreen({super.key, required this.currentCoachId});

  @override
  State<CoachSelectionScreen> createState() => _CoachSelectionScreenState();
}

class _CoachSelectionScreenState extends State<CoachSelectionScreen> {
  late String _selectedCoachId;
  bool _isSaving = false;

  final List<Map<String, String>> _coaches = [
    {
      'id': 'veer',
      'name': 'Coach Veer',
      'role': 'Elite Performance Coach',
      'avatar': 'assets/images/coach_jax.png',
      'description':
          'Professional athlete behavior and high-intensity training expert.',
      'personality': 'Aggressive, Motivating, disciplined',
    },
    {
      'id': 'daksha',
      'name': 'Daksha AI',
      'role': 'Futuristic Data Analyst',
      'avatar': 'assets/images/ai_agent.png',
      'description':
          'Pure AI logic specializing in bio-metric optimization and efficiency.',
      'personality': 'Analytical, Precise, Cold but efficient',
    },
    {
      'id': 'shanti',
      'name': 'Coach Shanti',
      'role': 'Mindfulness & Recovery',
      'avatar': 'assets/images/coach_aura.png',
      'description':
          'Expert in breathwork, yoga, and holistic recovery systems.',
      'personality': 'Zen, Calm, Encouraging',
    },
    {
      'id': 'vikram',
      'name': 'Coach Vikram',
      'role': 'Strength & Power',
      'avatar': 'assets/images/coach_titan.png',
      'description':
          'Specialist in powerlifting, maximum strength gain, and peak output.',
      'personality': 'Intense, Brutal, Disciplined',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedCoachId = widget.currentCoachId;
  }

  Future<void> _saveCoach() async {
    setState(() => _isSaving = true);
    try {
      await ApiService.updateProfile({'active_coach_id': _selectedCoachId});
      if (mounted) {
        Navigator.pop(context, true); // Return true to indicate change
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update coach: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Choose Your Coach',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: Text(
              'Select the AI personality that best fits your training style.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _coaches.length,
              itemBuilder: (context, index) {
                final coach = _coaches[index];
                final isSelected = _selectedCoachId == coach['id'];
                final String coachId = coach['id']!;
                Color accentColor;
                if (coachId == 'daksha') {
                  accentColor = const Color(0xFF00F2FF);
                } else if (coachId == 'shanti') {
                  accentColor = const Color(0xFFA020F0); // Purple
                } else if (coachId == 'vikram') {
                  accentColor = const Color(0xFFFF0000); // Red
                } else {
                  accentColor = const Color(
                    0xFFFF8C00,
                  ); // Default Orange (Veer)
                }

                return GestureDetector(
                  onTap: () => setState(() => _selectedCoachId = coach['id']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accentColor.withValues(alpha: 0.05)
                          : const Color(0xFF131313),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: isSelected
                            ? accentColor
                            : Colors.white.withOpacity(0.05),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: accentColor.withOpacity(0.3),
                                  width: 2,
                                ),
                                image: DecorationImage(
                                  image: AssetImage(coach['avatar']!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    coach['name']!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    coach['role']!,
                                    style: TextStyle(
                                      color: accentColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle,
                                color: accentColor,
                                size: 28,
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          coach['description']!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: coach['personality']!
                              .split(', ')
                              .map(
                                (trait) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    trait,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveCoach,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedCoachId == 'daksha'
                      ? const Color(0xFF00F2FF)
                      : (_selectedCoachId == 'shanti'
                            ? const Color(0xFFA020F0)
                            : (_selectedCoachId == 'vikram'
                                  ? const Color(0xFFFF0000)
                                  : const Color(0xFFFF8C00))),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                        'Select Coach',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
