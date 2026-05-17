import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xidmat_app/core/providers/booking_provider.dart';
import 'package:xidmat_app/core/widgets/glass_card.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = Provider.of<BookingProvider>(context);
    final providerName = booking.selectedProvider?['name'] ?? 'Your Technician';
    final schedule = '${booking.selectedDate ?? 'Today'}, ${booking.selectedTime ?? '10:30 AM'}';

    return Scaffold(
      body: Stack(
        children: [
          // Success Glow Background
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success Icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
                    border: Border.all(color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.3), width: 2),
                  ),
                  child: Icon(Icons.check_rounded, size: 50, color: Theme.of(context).colorScheme.tertiary),
                ),
                const SizedBox(height: 32),
                
                Text(
                  'Booking Confirmed!',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your technician is being notified and will be with you shortly.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                
                const SizedBox(height: 48),
                
                // Summary Glass Card
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _summaryRow(context, 'Technician', providerName),
                      const SizedBox(height: 16),
                      _summaryRow(context, 'Schedule', schedule),
                      const SizedBox(height: 16),
                      _summaryRow(context, 'Location', 'Skytree Tower, 41-B...'),
                    ],
                  ),
                ),
                
                const SizedBox(height: 64),
                
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/tracking');
                  },
                  child: const Text('Track Job'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false),
                  child: const Text('Go to Dashboard', style: TextStyle(color: Colors.white70)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
