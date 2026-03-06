import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CustomPlanScreen extends StatefulWidget {
  const CustomPlanScreen({super.key});

  @override
  State<CustomPlanScreen> createState() => _CustomPlanScreenState();
}

class _CustomPlanScreenState extends State<CustomPlanScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _generatedPlan;
  String? _error;

  Future<void> _generatePlan() async {
    if (_controller.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final plan = await ApiService.generateCustomPlan(_controller.text);
      setState(() {
        _generatedPlan = plan;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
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
          'CUSTOM AI PLAN',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIntroduction(),
            const SizedBox(height: 32),
            _buildInputSection(),
            const SizedBox(height: 32),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFF00F2FF)),
              )
            else if (_error != null)
              _buildError()
            else if (_generatedPlan != null)
              _buildPlanDisplay(),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroduction() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF00F2FF).withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00F2FF).withOpacity(0.1)),
      ),
      child: const Row(
        children: [
          Icon(Icons.auto_awesome, color: Color(0xFF00F2FF), size: 30),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Describe your goal - like "Six-pack abs" or "Mr. India prep". Our AI will use your body scan to build a professional plan.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText:
                'e.g., I want to build a six-pack in 3 months with high definition...',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
            filled: true,
            fillColor: const Color(0xFF1A1A1A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(20),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: _generatePlan,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00F2FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              'GENERATE ELITE PLAN',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Center(
      child: Text(
        'Error: $_error',
        style: const TextStyle(color: Colors.redAccent),
      ),
    );
  }

  Widget _buildPlanDisplay() {
    final workout = _generatedPlan!['workout'];
    final diet = _generatedPlan!['diet'];
    final summary = _generatedPlan!['summary'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR ELITE COACH SAYS:',
          style: TextStyle(
            color: Color(0xFF00F2FF),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          summary ?? 'Success! Plan generated.',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 32),
        _buildSectionHeader(
          'WORKOUT PLAN: ${workout['workout_name']}',
          Icons.fitness_center,
        ),
        const SizedBox(height: 12),
        ...((workout['exercises'] as List).map(
          (ex) => _buildItemTile(ex['name'], '${ex['sets']}x${ex['reps']}'),
        )),
        const SizedBox(height: 32),
        _buildSectionHeader(
          'DIET PLAN: ${diet['plan_name']}',
          Icons.restaurant,
        ),
        const SizedBox(height: 12),
        ...((diet['meals'] as List).map(
          (meal) => _buildItemTile(meal['name'], '${meal['calories']} kcal'),
        )),
        const SizedBox(height: 40),
        Center(
          child: TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Elite Plan Activated! AI Coach is now monitoring your progress.',
                  ),
                  backgroundColor: Color(0xFF00F2FF),
                  duration: Duration(seconds: 3),
                ),
              );
              Future.delayed(const Duration(seconds: 1), () {
                if (mounted) Navigator.pop(context);
              });
            },
            icon: const Icon(Icons.check_circle, color: Color(0xFF00F2FF)),
            label: const Text(
              'GOT IT, BACK TO WORKOUTS',
              style: TextStyle(color: Color(0xFF00F2FF)),
            ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00F2FF), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItemTile(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
