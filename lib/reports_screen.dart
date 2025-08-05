import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'guest.dart';
import 'booking.dart';
import 'custom_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<Guest>>(
      valueListenable: Hive.box<Guest>('guests').listenable(),
      builder: (context, guestsBox, _) {
        final now = DateTime.now();
        final upcomingCheckouts = guestsBox.values.where((guest) {
          return guest.checkOutDate.isAfter(now) && guest.checkOutDate.isBefore(now.add(const Duration(days: 7)));
        }).toList();

        final checkedInGuests = guestsBox.values.where((guest) {
          return guest.checkInDate.isBefore(now) && guest.checkOutDate.isAfter(now);
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              Text('Reports', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              CustomCard(
                title: 'Current Occupancy',
                value: '${checkedInGuests.length}',
                icon: Icons.hotel,
              ),
              const SizedBox(height: 16),
              CustomCard(
                title: 'Upcoming Check-outs (Next 7 Days)',
                value: '${upcomingCheckouts.length}',
                icon: Icons.calendar_today,
              ),
              const SizedBox(height: 24),
              if (checkedInGuests.isNotEmpty) ...[
                Text('Guests Currently Checked In', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...checkedInGuests.map((guest) => _buildGuestReportTile(guest)),
                const Divider(),
              ],
              if (upcomingCheckouts.isNotEmpty) ...[
                Text('Upcoming Check-outs', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...upcomingCheckouts.map((guest) => _buildGuestReportTile(guest)),
              ],
              if (checkedInGuests.isEmpty && upcomingCheckouts.isEmpty)
                const Center(child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No relevant reports available.'),
                )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGuestReportTile(Guest guest) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: ListTile(
        title: Text(guest.name),
        subtitle: Text('Room: ${guest.roomNumber} | Check-out: ${DateFormat('MMM d, yyyy').format(guest.checkOutDate)}'),
      ),
    );
  }
}



class CustomCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const CustomCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).primaryColor, size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
