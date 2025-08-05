import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hotel_registration/custom_list_tile.dart';
import 'package:intl/intl.dart';

import 'guest.dart';
import 'booking.dart';
import 'add_edit_guest_screen.dart';
import 'add_edit_booking_screen.dart';
import 'guest_details_screen.dart';
import 'booking_details_screen.dart';
import 'reports_screen.dart';
import 'custom_card.dart' hide CustomCard;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const _DashboardScreen(),
    const _GuestsScreen(),
    const _BookingsScreen(),
    const ReportsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Manager'),
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Guests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Reports',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}

class _DashboardScreen extends StatelessWidget {
  const _DashboardScreen();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<Guest>>(
      valueListenable: Hive.box<Guest>('guests').listenable(),
      builder: (context, guestsBox, _) {
        final checkedInGuests = guestsBox.values.where((guest) {
          final now = DateTime.now();
          return guest.checkInDate.isBefore(now) && guest.checkOutDate.isAfter(now);
        }).length;

        final upcomingCheckIns = guestsBox.values.where((guest) {
          final now = DateTime.now();
          return guest.checkInDate.isAfter(now.subtract(const Duration(days: 1))) && guest.checkInDate.isBefore(now.add(const Duration(days: 7)));
        }).length;
        
        final guests = guestsBox.values.toList();
        final bookings = Hive.box<Booking>('bookings').values.toList();

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              Text(
                'Dashboard',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: CustomCard(
                      title: 'Current Guests',
                      value: '$checkedInGuests',
                      icon: Icons.person_pin_circle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomCard(
                      title: 'Total Bookings',
                      value: '${bookings.length}',
                      icon: Icons.book,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: CustomCard(
                      title: 'Upcoming Check-ins',
                      value: '$upcomingCheckIns',
                      icon: Icons.access_time,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomCard(
                      title: 'Total Rooms',
                      value: '120', // Example static value
                      icon: Icons.hotel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AddEditGuestScreen()));
                },
                icon: const Icon(Icons.add),
                label: const Text('Add New Guest'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade100,
                  foregroundColor: Colors.blue.shade900,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AddEditBookingScreen()));
                },
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add New Booking'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade100,
                  foregroundColor: Colors.blue.shade900,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GuestsScreen extends StatelessWidget {
  const _GuestsScreen();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Guest>('guests').listenable(),
      builder: (context, Box<Guest> box, _) {
        if (box.isEmpty) {
          return const Center(child: Text('No guests added yet.'));
        }
        return ListView.builder(
          itemCount: box.length,
          itemBuilder: (context, index) {
            final guest = box.getAt(index)!;
            return CustomListTile(
              title: guest.name,
              subtitle: 'Room: ${guest.roomNumber} | Check-in: ${DateFormat('MMM d, yyyy').format(guest.checkInDate)}',
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => GuestDetailsScreen(guest: guest)));
              },
            );
          },
        );
      },
    );
  }
}

class _BookingsScreen extends StatelessWidget {
  const _BookingsScreen();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Booking>('bookings').listenable(),
      builder: (context, Box<Booking> box, _) {
        if (box.isEmpty) {
          return const Center(child: Text('No bookings added yet.'));
        }
        return ListView.builder(
          itemCount: box.length,
          itemBuilder: (context, index) {
            final booking = box.getAt(index)!;
            final guest = Hive.box<Guest>('guests').get(booking.guestId);
            return CustomListTile(
              title: guest?.name ?? 'Unknown Guest',
              subtitle: 'Room: ${booking.roomNumber} | Status: ${booking.status}',
              onTap: () {
                if (guest != null) {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => BookingDetailsScreen(booking: booking, guest: guest)));
                } else {
                  // Handle case where guest data is missing
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Guest data not found for this booking.')),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}
