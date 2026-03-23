import 'package:equatable/equatable.dart';

/// Contact model representing a user contact
class Contact extends Equatable {
  final String id;
  final String name;
  final String phoneNumber;
  final String avatar;
  final bool isOnline;
  final DateTime? lastSeen;

  const Contact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.avatar,
    this.isOnline = false,
    this.lastSeen,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        phoneNumber,
        avatar,
        isOnline,
        lastSeen,
      ];
}