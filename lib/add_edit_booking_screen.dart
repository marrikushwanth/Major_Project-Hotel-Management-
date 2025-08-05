import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'booking.dart';
import 'guest.dart';
import 'database_service.dart';

class AddEditBookingScreen extends StatefulWidget {
  final Booking? booking;

  const AddEditBookingScreen({super.key, this.booking});

  @override
  State<AddEditBookingScreen> createState() => _AddEditBookingScreenState();
}

class _AddEditBookingScreenState extends State<AddEditBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedGuestId;
  final _roomController = TextEditingController();
  final _priceController = TextEditingController();
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));
  String _status = 'confirmed';

  List<Guest> _guests = [];
  
  @override
  void initState() {
    super.initState();
    _guests = DatabaseService().getGuests();

    if (widget.booking != null) {
      _selectedGuestId = widget.booking!.guestId;
      _roomController.text = widget.booking!.roomNumber;
      _priceController.text = widget.booking!.price.toStringAsFixed(2);
      _checkInDate = widget.booking!.checkInDate;
      _checkOutDate = widget.booking!.checkOutDate;
      _status = widget.booking!.status;
    }
  }

  @override
  void dispose() {
    _roomController.dispose();
    _priceController.dispose();
    super.dispose();
  }
  
  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? _checkInDate : _checkOutDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != (isCheckIn ? _checkInDate : _checkOutDate)) {
      setState(() {
        if (isCheckIn) {
          _checkInDate = picked;
          if (_checkOutDate.isAfter(_checkInDate)) {
            _checkOutDate = _checkInDate.add(const Duration(days: 1));
          }
        } else {
          _checkOutDate = picked;
        }
      });
    }
  }

  void _saveBooking() {
    if (_formKey.currentState!.validate() && _selectedGuestId != null) {
      final booking = Booking(
        id: widget.booking?.id ?? const Uuid().v4(),
        guestId: _selectedGuestId!,
        roomNumber: _roomController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
        checkInDate: _checkInDate,
        checkOutDate: _checkOutDate,
        status: _status,
      );

      if (widget.booking == null) {
        DatabaseService().addBooking(booking);
      } else {
        DatabaseService().updateBooking(booking);
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking ${widget.booking == null ? 'added' : 'updated'} successfully!')),
      );
    } else {
      if (_selectedGuestId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a guest.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.booking == null ? 'Add New Booking' : 'Edit Booking'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Select Guest', border: OutlineInputBorder()),
                value: _selectedGuestId,
                items: _guests.map((Guest guest) {
                  return DropdownMenuItem<String>(
                    value: guest.id,
                    child: Text(guest.name),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedGuestId = newValue;
                  });
                },
                validator: (value) => value == null ? 'Please select a guest' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(labelText: 'Room Number', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Please enter a room number' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty || double.tryParse(value) == null ? 'Please enter a valid price' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text('Check-in Date: ${DateFormat('MMM d, yyyy').format(_checkInDate)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDate(context, true),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade400)),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text('Check-out Date: ${DateFormat('MMM d, yyyy').format(_checkOutDate)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDate(context, false),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade400)),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                value: _status,
                items: ['confirmed', 'pending', 'cancelled'].map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _status = newValue!;
                  });
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saveBooking,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(widget.booking == null ? 'Add Booking' : 'Update Booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

