import 'package:flutter/material.dart';
import 'package:xidmat_app/core/widgets/glass_card.dart';

class IntentConfirmationScreen extends StatelessWidget {
  const IntentConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Confirm Intent'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Xidmat parsed your request. Does this look right?',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 32),
            
            // Confidence Indicator
            Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: CircularProgressIndicator(
                          value: 0.94,
                          strokeWidth: 8,
                          backgroundColor: Colors.white10,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            '94%',
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
                          ),
                          Text(
                            'Confident',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Extracted Details
            Text('Extracted Details', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            _detailRow(context, Icons.build_outlined, 'Service Type', 'AC Repair'),
            _detailRow(context, Icons.location_on_outlined, 'Location', 'Gulshan-e-Iqbal, Karachi'),
            _detailRow(context, Icons.calendar_today_outlined, 'Schedule', 'Tomorrow, 4:00 PM'),
            _detailRow(context, Icons.priority_high_outlined, 'Urgency', 'Emergency Repair', isLast: true),
            
            const Spacer(),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      side: BorderSide(color: Colors.white.withOpacity(0.2)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                    ),
                    child: const Text('Edit Details', style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/providers'),
                    child: const Text('Find Providers'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(BuildContext context, IconData icon, String label, String value, {bool isLast = false}) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall),
                Text(value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 16)),
              ],
            ),
          ],
        ),
        if (!isLast) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Divider(color: Colors.white.withOpacity(0.05)),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
