import 'package:hive_flutter/hive_flutter.dart';

part 'booking.g.dart';

@HiveType(typeId: 1)
class Booking extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String guestId;

  @HiveField(2)
  final String roomNumber;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final DateTime checkInDate;

  @HiveField(5)
  final DateTime checkOutDate;

  @HiveField(6)
  String status; 

  Booking({
    required this.id,
    required this.guestId,
    required this.roomNumber,
    required this.price,
    required this.checkInDate,
    required this.checkOutDate,
    this.status = 'confirmed',
  });
}
