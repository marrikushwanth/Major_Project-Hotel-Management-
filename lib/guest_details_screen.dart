import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'guest.dart';
import 'database_service.dart';
import 'add_edit_guest_screen.dart';

class GuestDetailsScreen extends StatelessWidget {
  final Guest guest;

  const GuestDetailsScreen({super.key, required this.guest});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(guest.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => AddEditGuestScreen(guest: guest)));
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
            _buildDetailCard(context, 'Contact Number', guest.contactNumber, Icons.phone),
            _buildDetailCard(context, 'Email', guest.email, Icons.email),
            _buildDetailCard(context, 'Room Number', guest.roomNumber, Icons.room),
            _buildDetailCard(context, 'Check-in Date', DateFormat('MMM d, yyyy').format(guest.checkInDate), Icons.date_range),
            _buildDetailCard(context, 'Check-out Date', DateFormat('MMM d, yyyy').format(guest.checkOutDate), Icons.date_range),
          ],
        ),
      ),
    );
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
          content: Text('Are you sure you want to delete ${guest.name}?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                DatabaseService().deleteGuest(guest.id);
                Navigator.of(context).pop(); 
                Navigator.of(context).pop(); 
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${guest.name} deleted successfully.')),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
