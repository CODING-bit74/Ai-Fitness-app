import 'package:flutter/material.dart';
import 'home_screen.dart';
import '../services/api_service.dart';

class FitnessGoalScreen extends StatefulWidget {
  final int age;
  final double weight;
  final String weightUnit;
  final int height;
  final String heightUnit;

  const FitnessGoalScreen({
    super.key,
    required this.age,
    required this.weight,
    required this.weightUnit,
    required this.height,
    required this.heightUnit,
  });

  @override
  State<FitnessGoalScreen> createState() => _FitnessGoalScreenState();
}

class _FitnessGoalScreenState extends State<FitnessGoalScreen>
    with SingleTickerProviderStateMixin {
  String _selectedGoal = 'Lose Weight';
  bool _isLoading = false;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);

    try {
      await ApiService.saveOnboardingProfile(
        widget.age,
        widget.weight,
        widget.weightUnit,
        widget.height,
        widget.heightUnit,
        _selectedGoal,
      );

      if (!mounted) return;

      // Navigate to the Dashboard or Home Screen here
      // For now, we will show a success dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E20),
          title: const Text('Success!', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Your profile has been saved successfully.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
                );
              },
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFFFF9800)),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF161618),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar with Back Button and Progress Indicator
              _buildAnimatedItem(
                delay: 0.0,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1E1E20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ProgressDot(isActive: true),
                            SizedBox(width: 8),
                            _ProgressDot(isActive: false),
                            SizedBox(width: 8),
                            _ProgressDot(isActive: false),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 36), // Balance the back button
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Title
              _buildAnimatedItem(
                delay: 0.1,
                child: const Column(
                  children: [
                    Center(
                      child: Text(
                        'Tailor Your\nExperience',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Select your primary fitness goal so our\nAI can build your perfect plan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Goal Options
              _buildAnimatedItem(
                delay: 0.2,
                child: _buildGoalOption(
                  title: 'Lose Weight',
                  subtitle: 'Focused on calorie\nburning and cardio',
                  icon: Icons.monitor_weight_outlined,
                  isSelected: _selectedGoal == 'Lose Weight',
                  onTap: () => setState(() => _selectedGoal = 'Lose Weight'),
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedItem(
                delay: 0.3,
                child: _buildGoalOption(
                  title: 'Build Muscle',
                  subtitle: 'Strength training and\nhypertrophy',
                  icon: Icons.fitness_center_outlined,
                  isSelected: _selectedGoal == 'Build Muscle',
                  onTap: () => setState(() => _selectedGoal = 'Build Muscle'),
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedItem(
                delay: 0.4,
                child: _buildGoalOption(
                  title: 'Stay Fit',
                  subtitle: 'Maintenance and general\nhealth',
                  icon: Icons.favorite_border_outlined,
                  isSelected: _selectedGoal == 'Stay Fit',
                  onTap: () => setState(() => _selectedGoal = 'Stay Fit'),
                ),
              ),
              const SizedBox(height: 48),

              // Get Started Button
              _buildAnimatedItem(
                delay: 0.5,
                child: Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: const Color(0xFFFF9800),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF9800).withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _isLoading ? null : _saveProfile,
                      borderRadius: BorderRadius.circular(30),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isLoading)
                            const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          else
                            const Text(
                              'Get Started',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          const SizedBox(width: 8),
                          if (!_isLoading)
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 24,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Footer
              _buildAnimatedItem(
                delay: 0.6,
                child: Center(
                  child: Text(
                    'By continuing, you agree to our Terms of Service and\nPrivacy Policy. AI-generated plans should be discussed\nwith a professional.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedItem({required double delay, required Widget child}) {
    final double end = (delay + 0.2).clamp(0.0, 1.0);
    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(delay, end, curve: Curves.easeIn),
        ),
      ),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
            .animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(delay, end, curve: Curves.easeOutCubic),
              ),
            ),
        child: child,
      ),
    );
  }

  Widget _buildGoalOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF252528) : const Color(0xFF1E1E20),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFF9800)
                : Colors.white.withValues(alpha: 0.05),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF9800).withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFF9800)
                    : Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.white70,
                size: 28,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFFFF9800),
                size: 28,
              ),
          ],
        ),
      ),
    );
  }
}

class _ProgressDot extends StatelessWidget {
  final bool isActive;

  const _ProgressDot({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 4,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFF9800) : const Color(0xFF2A2A2C),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
