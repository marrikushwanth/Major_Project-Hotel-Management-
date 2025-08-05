import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'booking.dart';
import 'guest.dart';
import 'database_service.dart';
import 'add_edit_booking_screen.dart';

class BookingDetailsScreen extends StatelessWidget {
  final Booking booking;
  final Guest guest;

  const BookingDetailsScreen({super.key, required this.booking, required this.guest});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddEditBookingScreen(booking: booking)));
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              _confirmDelete(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildDetailCard(context, 'Guest Name', guest.name, Icons.person),
            _buildDetailCard(context, 'Room Number', booking.roomNumber, Icons.room),
            _buildDetailCard(context, 'Price', '\$${booking.price.toStringAsFixed(2)}', Icons.attach_money),
            _buildDetailCard(context, 'Check-in Date', DateFormat('MMM d, yyyy').format(booking.checkInDate), Icons.date_range),
            _buildDetailCard(context, 'Check-out Date', DateFormat('MMM d, yyyy').format(booking.checkOutDate), Icons.date_range),
            _buildDetailCard(context, 'Status', booking.status, _getStatusIcon(booking.status)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    _showCommunicationDialog(context, 'SMS', 'Simulated SMS to ${guest.contactNumber}...');
                  },
                  icon: const Icon(Icons.sms),
                  label: const Text('Send SMS'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    _showCommunicationDialog(context, 'Email', 'Simulated email to ${guest.email}...');
                  },
                  icon: const Icon(Icons.email),
                  label: const Text('Send Email'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Icons.check_circle;
      case 'pending':
        return Icons.schedule;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }
  
  Widget _buildDetailCard(BuildContext context, String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }
  
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text('Are you sure you want to delete this booking?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                DatabaseService().deleteBooking(booking.id);
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to the booking list
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Booking deleted successfully.')),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _showCommunicationDialog(BuildContext context, String type, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Simulated $type'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
