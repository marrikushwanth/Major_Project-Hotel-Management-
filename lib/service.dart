import 'package:hive_flutter/hive_flutter.dart';
import 'guest.dart';
import 'booking.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  
  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  late Box<Guest> guestsBox;
  late Box<Booking> bookingsBox;

  static Future<void> init() async {
    _instance.guestsBox = Hive.box<Guest>('guests');
    _instance.bookingsBox = Hive.box<Booking>('bookings');
  }

  Future<void> addGuest(Guest guest) async {
    await guestsBox.put(guest.id, guest);
  }

  List<Guest> getGuests() {
    return guestsBox.values.toList();
  }

  Guest? getGuestById(String id) {
    return guestsBox.get(id);
  }

  Future<void> updateGuest(Guest guest) async {
    await guestsBox.put(guest.id, guest);
  }

  Future<void> deleteGuest(String id) async {
    await guestsBox.delete(id);
  }

  Future<void> addBooking(Booking booking) async {
    await bookingsBox.put(booking.id, booking);
  }

  List<Booking> getBookings() {
    return bookingsBox.values.toList();
  }

  Booking? getBookingById(String id) {
    return bookingsBox.get(id);
  }

  Future<void> updateBooking(Booking booking) async {
    await bookingsBox.put(booking.id, booking);
  }

  Future<void> deleteBooking(String id) async {
    await bookingsBox.delete(id);
  }
}
