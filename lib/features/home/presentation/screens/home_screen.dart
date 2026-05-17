import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xidmat_app/core/providers/user_provider.dart';
import 'package:xidmat_app/core/widgets/glass_card.dart';
import 'package:xidmat_app/features/booking/data/services/provider_api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _apiService = ProviderApiService();
  bool _isSearching = false;

  Future<void> _handleAISearch() async {
    if (_searchController.text.isEmpty) return;

    setState(() => _isSearching = true);
    
    final result = await _apiService.analyzeIntent(_searchController.text);
    
    if (!mounted) return;
    setState(() => _isSearching = false);

    if (result != null) {
      // For now, we go to providers list with the detected category
      Navigator.pushNamed(
        context, 
        '/providers', 
        arguments: {'category': result['category']},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final name = user?['name'] ?? 'Aryan';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, $name',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'What can we help you with today?',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      ),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=aryan'),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // AI Search Bar
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                borderRadius: 99,
                child: Row(
                  children: [
                    Icon(Icons.chat_bubble_outline, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onSubmitted: (_) => _handleAISearch(),
                        decoration: const InputDecoration(
                          hintText: 'Type your request...',
                          hintStyle: TextStyle(color: Colors.white38),
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (_isSearching)
                      const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    else
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _handleAISearch,
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            child: const Icon(Icons.arrow_upward, color: Colors.black, size: 20),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Categories Grid
              Text(
                'Explore Services',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                children: const [
                  CategoryItem(icon: Icons.flash_on, label: 'Electrician'),
                  CategoryItem(icon: Icons.water_drop, label: 'Plumber'),
                  CategoryItem(icon: Icons.ac_unit, label: 'AC Repair'),
                  CategoryItem(icon: Icons.settings, label: 'Mechanic'),
                  CategoryItem(icon: Icons.cleaning_services, label: 'Cleaning'),
                  CategoryItem(icon: Icons.pest_control, label: 'Pest Control'),
                  CategoryItem(icon: Icons.brush, label: 'Painter'),
                  CategoryItem(icon: Icons.more_horiz, label: 'More'),
                ],
              ),

              const SizedBox(height: 40),

              // Recent Bookings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Bookings',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(context, '/history'),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'View All',
                          style: TextStyle(color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.pushNamed(context, '/history'),
                  borderRadius: BorderRadius.circular(16),
                  child: const BookingCard(
                    service: 'Engine Tuning',
                    date: 'Oct 22, 10:30 AM',
                    status: 'In Progress',
                  ),
                ),
              ),
              const SizedBox(height: 100), // Space for bottom nav
            ],
          ),
        ),
      ),
      bottomNavigationBar: const FloatingBottomNav(),
    );
  }
}

class CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const CategoryItem({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, '/providers'),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  final String service;
  final String date;
  final String status;

  const BookingCard({
    super.key,
    required this.service,
    required this.date,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.history),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 4),
                Text(date, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white38)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F25).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _navItem(context, Icons.home_filled, true, '/home'),
          _navItem(context, Icons.calendar_today, false, '/history'),
          _navItem(context, Icons.notifications_none, false, '/history'),
          _navItem(context, Icons.person_outline, false, '/profile-setup'),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, IconData icon, bool isActive, String route) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Icon(
            icon,
            color: isActive ? Colors.white : Colors.white38,
            size: 28,
          ),
        ),
      ),
    );
  }
}
