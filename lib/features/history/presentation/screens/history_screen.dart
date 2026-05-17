import 'package:flutter/material.dart';
import 'package:xidmat_app/core/widgets/glass_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Services'),
          backgroundColor: Colors.transparent,
          bottom: TabBar(
            indicatorColor: Theme.of(context).colorScheme.primary,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Colors.white38,
            tabs: const [
              Tab(text: 'Ongoing'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _HistoryList(status: 'Ongoing'),
            _HistoryList(status: 'Completed'),
          ],
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  final String status;
  const _HistoryList({required this.status});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: status == 'Ongoing' ? 1 : 5,
      itemBuilder: (context, index) {
        return _HistoryCard(
          service: index % 2 == 0 ? 'AC Servicing' : 'Electrical Repair',
          technician: 'Ali AC Services',
          date: 'Oct 24, 2024',
          price: 'PKR 1,500',
          isCompleted: status == 'Completed',
        );
      },
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final String service;
  final String technician;
  final String date;
  final String price;
  final bool isCompleted;

  const _HistoryCard({
    required this.service,
    required this.technician,
    required this.date,
    required this.price,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_circle_outline : Icons.pending_actions,
                    color: isCompleted ? Colors.greenAccent : Colors.amberAccent,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(technician, style: const TextStyle(color: Colors.white38, fontSize: 14)),
                    ],
                  ),
                ),
                Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 32, color: Colors.white10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ElevatedButton(
                  onPressed: () {
                    if (isCompleted) {
                      Navigator.pushNamed(context, '/feedback');
                    } else {
                      Navigator.pushNamed(context, '/tracking');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 36),
                    backgroundColor: Colors.white.withValues(alpha: 0.05),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(isCompleted ? 'Rate Service' : 'Track Job', style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
