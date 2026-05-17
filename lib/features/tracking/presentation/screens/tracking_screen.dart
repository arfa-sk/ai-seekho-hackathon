import 'package:flutter/material.dart';
import 'package:xidmat_app/core/widgets/glass_card.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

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
        title: const Text('Live Tracking'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.phone_outlined), onPressed: () {}),
        ],
      ),
      body: Stack(
        children: [
          // Placeholder for Map
          Container(
            color: const Color(0xFF131318),
            child: const Center(
              child: Text('Map View Integration Here', style: TextStyle(color: Colors.white24)),
            ),
          ),
          
          // Tracking Card Overlay
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: GlassCard(
                blur: 30,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=tech1'),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Ali AC Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text('On the way • 8 mins away', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.message_outlined, color: Theme.of(context).colorScheme.primary, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    // Stepper
                    Row(
                      children: [
                        _step(context, 'Confirmed', true, true),
                        _step(context, 'En Route', true, false),
                        _step(context, 'Arrived', false, false),
                        _step(context, 'Finished', false, false),
                      ],
                    ),
                    
                    const SizedBox(height: 32),
                    
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pushNamed(context, '/feedback'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Complete Job'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pushNamed(context, '/dispute'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.05),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Report Issue'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _step(BuildContext context, String label, bool isCompleted, bool isFirst) {
    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              if (!isFirst)
                Expanded(
                  child: Container(
                    height: 2,
                    color: isCompleted ? Theme.of(context).colorScheme.primary : Colors.white10,
                  ),
                ),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? Theme.of(context).colorScheme.primary : Colors.white10,
                  boxShadow: isCompleted ? [
                    BoxShadow(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4), blurRadius: 10)
                  ] : null,
                ),
              ),
              if (label != 'Finished')
                Expanded(
                  child: Container(
                    height: 2,
                    color: isCompleted ? Theme.of(context).colorScheme.primary : Colors.white10,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isCompleted ? Colors.white : Colors.white38,
              fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
