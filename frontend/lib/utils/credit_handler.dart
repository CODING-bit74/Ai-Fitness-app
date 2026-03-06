import 'package:flutter/material.dart';
import '../screens/subscription_screen.dart';

class CreditHandler {
  static bool handlePotentialCreditError(BuildContext context, Object error) {
    if (error.toString().toLowerCase().contains('insufficient ai credit')) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            'Out of AI Credits 🔋',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'You have run out of AI credits. Please purchase a credit pack to continue using AI features.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8C00),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                );
              },
              child: const Text(
                'Top Up',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
      return true; // Error was handled
    }
    return false; // Not a credit error
  }
}
