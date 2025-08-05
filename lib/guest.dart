import 'package:hive_flutter/hive_flutter.dart';

part 'guest.g.dart';

@HiveType(typeId: 0)
class Guest extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String contactNumber;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final DateTime checkInDate;

  @HiveField(5)
  final DateTime checkOutDate;

  @HiveField(6)
  final String roomNumber;

  Guest({
    required this.id,
    required this.name,
    required this.contactNumber,
    required this.email,
    required this.checkInDate,
    required this.checkOutDate,
    required this.roomNumber,
  });
}
