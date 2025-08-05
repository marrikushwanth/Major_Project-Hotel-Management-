import 'package:flutter/material.dart';
import 'guest.dart';
import 'database_service.dart';
import 'package:uuid/uuid.dart';


class AddEditGuestScreen extends StatefulWidget {
  final Guest? guest;

  const AddEditGuestScreen({super.key, this.guest});

  @override
  State<AddEditGuestScreen> createState() => _AddEditGuestScreenState();
}

class _AddEditGuestScreenState extends State<AddEditGuestScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _contactController;
  late TextEditingController _emailController;
  late TextEditingController _roomController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.guest?.name ?? '');
    _contactController = TextEditingController(text: widget.guest?.contactNumber ?? '');
    _emailController = TextEditingController(text: widget.guest?.email ?? '');
    _roomController = TextEditingController(text: widget.guest?.roomNumber ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  void _saveGuest() {

    if (_formKey.currentState!.validate()) {
      final newGuest = Guest(
        id: widget.guest?.id ?? const Uuid().v4(),
        name: _nameController.text,
        contactNumber: _contactController.text,
        email: _emailController.text,
        roomNumber: _roomController.text,
        checkInDate: DateTime.now(),
        checkOutDate: DateTime.now().add(const Duration(days: 1)),
      );

      if (widget.guest == null) {
        DatabaseService().addGuest(newGuest);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Guest added successfully")),
        );
      } else {
        DatabaseService().updateGuest(newGuest);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Guest updated successfully")),
        );
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.guest == null ? 'Add Guest' : 'Edit Guest'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value!.isEmpty ? 'Please enter name' : null,
              ),
              TextFormField(
                controller: _contactController,
                decoration: const InputDecoration(labelText: 'Contact Number'),
                validator: (value) => value!.isEmpty ? 'Please enter contact number' : null,
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => value!.isEmpty ? 'Please enter email' : null,
              ),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(labelText: 'Room Number'),
                validator: (value) => value!.isEmpty ? 'Please enter room number' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveGuest,
                child: Text(widget.guest == null ? 'Add Guest' : 'Update Guest'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
