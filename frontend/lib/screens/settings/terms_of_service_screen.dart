import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Terms of Service',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Please read these terms carefully before using our services. By accessing or using the app, you agree to bound by these terms.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            _buildTermSection(
              '1. Acceptance of Terms',
              'By creating an account or using the FitAI application, you agree to these Terms of Service and our Privacy Policy. If you do not agree to these terms, please do not use our services.',
            ),
            _buildTermSection(
              '2. User Responsibilities',
              'You are responsible for maintaining the confidentiality of your account credentials and for all activities that occur under your account. You agree to use the app only for lawful purposes.',
            ),
            _buildTermSection(
              '3. Physical Activity Notice',
              'FitAI provides fitness recommendations based on AI analysis. However, you should consult with a medical professional before starting any new exercise program. We are not responsible for any injuries sustained while following AI-generated plans.',
            ),
            _buildTermSection(
              '4. Privacy Policy & Data',
              'We collect and process your biometric data (weight, steps, heart rate) to provide personalized fitness insights. Your data is encrypted and handled according to our Privacy Policy.',
            ),
            _buildTermSection(
              '5. Intellectual Property',
              'The content, features, and functionality of FitAI are owned by us and are protected by international copyright, trademark, and other intellectual property laws.',
            ),
            _buildTermSection(
              '6. Account Termination',
              'We reserve the right to terminate or suspend your account at any time, without prior notice, for conduct that we believe violates these Terms of Service.',
            ),
            const SizedBox(height: 48),
            Center(
              child: Text(
                'Last Updated: March 2024',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.2),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTermSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8C00).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFFF8C00).withOpacity(0.3),
              ),
            ),
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFFFF8C00),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
