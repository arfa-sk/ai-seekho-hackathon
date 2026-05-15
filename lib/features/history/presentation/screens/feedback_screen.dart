import 'package:flutter/material.dart';
import 'package:xidmat_app/core/widgets/glass_card.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int _rating = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Experience'),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage('https://images.unsplash.com/photo-1621905251189-08b45d6a269e?q=80&w=2069&auto=format&fit=crop'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ali AC Services',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Job Completed Oct 24',
              style: TextStyle(color: Colors.white38),
            ),
            const SizedBox(height: 48),
            
            Text(
              'How was your experience?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            
            // Star Rating
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: index < _rating ? Colors.amber : Colors.white24,
                    size: 48,
                  ),
                  onPressed: () => setState(() => _rating = index + 1),
                );
              }),
            ),
            
            const SizedBox(height: 48),
            
            // Review Textbox
            const Expanded(
              child: GlassCard(
                padding: EdgeInsets.all(16),
                child: TextField(
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Describe your experience (optional)',
                    hintStyle: TextStyle(color: Colors.white24),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // Submit feedback
                Navigator.pop(context);
              },
              child: const Text('Submit Feedback'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Skip for now', style: TextStyle(color: Colors.white38)),
            ),
          ],
        ),
      ),
    );
  }
}
