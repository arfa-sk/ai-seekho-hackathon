import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xidmat_app/core/providers/booking_provider.dart';
import 'package:xidmat_app/core/widgets/glass_card.dart';

class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({super.key});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  int _selectedDateIndex = 1;
  int _selectedTimeIndex = 1;

  final List<String> _days = ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'];
  final List<String> _times = ['09:00 AM', '10:30 AM', '12:00 PM', '02:30 PM', '04:00 PM', '05:30 PM'];
  final List<bool> _availability = [true, true, false, true, true, true];

  @override
  void initState() {
    super.initState();
    // Initialize provider with default selection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final booking = Provider.of<BookingProvider>(context, listen: false);
      booking.setDate('25 ${_days[1]}'); // Default 25 Sat
      booking.setTime(_times[1]); // Default 10:30 AM
    });
  }

  @override
  Widget build(BuildContext context) {
    final booking = Provider.of<BookingProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Complete Your Booking'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Selection
            Text('Select Date', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(7, (index) {
                  final dayNum = (24 + index).toString();
                  final dayLabel = _days[index % 7];
                  return _DatePill(
                    day: dayNum,
                    label: dayLabel,
                    isSelected: _selectedDateIndex == index,
                    onTap: () {
                      setState(() {
                        _selectedDateIndex = index;
                      });
                      booking.setDate('$dayNum $dayLabel');
                    },
                  );
                }),
              ),
            ),
            const SizedBox(height: 32),

            // Time Slots
            Text('Available Slots', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(_times.length, (index) {
                return _TimeSlot(
                  time: _times[index],
                  isAvailable: _availability[index],
                  isSelected: _selectedTimeIndex == index,
                  onTap: () {
                    if (_availability[index]) {
                      setState(() {
                        _selectedTimeIndex = index;
                      });
                      booking.setTime(_times[index]);
                    }
                  },
                );
              }),
            ),
            const SizedBox(height: 32),

            // Job Complexity
            Text('Job Complexity', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            const Text(
              'Estimated duration: 1h 30m - 2h',
              style: TextStyle(color: Colors.white38),
            ),
            const SizedBox(height: 32),

            // Price Breakdown
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _priceRow('Base Inspection', 'PKR 1500'),
                  const SizedBox(height: 12),
                  _priceRow('Urgency Fee', 'PKR 400'),
                  const SizedBox(height: 12),
                  _priceRow('Distance', 'PKR 500'),
                  const SizedBox(height: 12),
                  Divider(color: Colors.white.withValues(alpha: 0.1)),
                  const SizedBox(height: 12),
                  _priceRow('Total Amount', 'PKR 2,400', isTotal: true),
                ],
              ),
            ),
            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/confirmation');
              },
              child: const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? Colors.white : Colors.white70,
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? const Color(0xFFACC7FF) : Colors.white,
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

class _DatePill extends StatelessWidget {
  final String day;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DatePill({required this.day, required this.label, this.isSelected = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              day,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.black54 : Colors.white38,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeSlot extends StatelessWidget {
  final String time;
  final bool isAvailable;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeSlot({required this.time, required this.isAvailable, this.isSelected = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary : (isAvailable ? Theme.of(context).colorScheme.surface : Colors.white.withValues(alpha: 0.05)),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: isSelected ? Colors.transparent : (isAvailable ? Colors.white10 : Colors.transparent),
          ),
        ),
        child: Text(
          time,
          style: TextStyle(
            color: isSelected ? Colors.black : (isAvailable ? Colors.white : Colors.white24),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
