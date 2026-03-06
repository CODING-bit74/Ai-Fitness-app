import 'package:flutter/material.dart';

class CapabilitiesSection extends StatelessWidget {
  final Function(String) onCapabilityTap;

  const CapabilitiesSection({super.key, required this.onCapabilityTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            'AI CAPABILITIES',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildCapabilityCard(
                'Workout\nGen',
                Icons.bolt,
                const Color(0xFF00F2FF),
              ),
              _buildCapabilityCard(
                'Diet\nPlanning',
                Icons.restaurant,
                Colors.blue,
              ),
              _buildCapabilityCard(
                'Form\nCorrection',
                Icons.camera_alt,
                Colors.green,
              ),
              _buildCapabilityCard('Voice\nCoaching', Icons.mic, Colors.purple),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCapabilityCard(String title, IconData icon, Color color) {
    return GestureDetector(
      onTap: () => onCapabilityTap(title),
      child: Container(
        width: 110,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
