import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xidmat_app/core/providers/booking_provider.dart';
import 'package:xidmat_app/core/widgets/glass_card.dart';
import 'package:xidmat_app/features/booking/data/services/provider_api_service.dart';

class ProviderListScreen extends StatefulWidget {
  const ProviderListScreen({super.key});

  @override
  State<ProviderListScreen> createState() => _ProviderListScreenState();
}

class _ProviderListScreenState extends State<ProviderListScreen> {
  final ProviderApiService _apiService = ProviderApiService();

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final category = args?['category'];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(category ?? 'Best Matches for You'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _apiService.fetchProviders(category: category),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No providers found in your area.'));
          }

          final providers = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: providers.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: ProviderMatchCard(provider: providers[index]),
              );
            },
          );
        },
      ),
    );
  }
}
class ProviderMatchCard extends StatelessWidget {
  final Map<String, dynamic> provider;
  const ProviderMatchCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Provider.of<BookingProvider>(context, listen: false).setProvider(provider);
        Navigator.pushNamed(context, '/provider-profile');
      },
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(provider['profile_image'] ?? 'https://i.pravatar.cc/150'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider['name'] ?? 'Unknown Provider',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${provider['category'] ?? 'Specialist'} • ${provider['neighborhood'] ?? 'Karachi'}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                      ),
                    ],
                  ),
                ),
                if (provider['is_verified'] == true)
                  const Icon(Icons.verified, color: Colors.blueAccent),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoChip(context, Icons.star, provider['rating']?.toString() ?? '0.0', Theme.of(context).colorScheme.tertiary),
                _infoChip(context, Icons.location_on, '1.2 km', Colors.white38),
                _infoChip(context, Icons.timer, '45 min', Colors.white38),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/provider-profile'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Text('View', style: TextStyle(fontSize: 14)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(BuildContext context, IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
