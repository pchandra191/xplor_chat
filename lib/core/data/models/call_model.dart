import 'package:equatable/equatable.dart';

/// Enum for call type
enum CallType {
  missed,
  received,
  outgoing,
}

/// Call model representing a call log entry
class Call extends Equatable {
  final String id;
  final String name;
  final String avatar;
  final DateTime time;
  final CallType callType;
  final int? duration; // in seconds

  const Call({
    required this.id,
    required this.name,
    required this.avatar,
    required this.time,
    required this.callType,
    this.duration,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        avatar,
        time,
        callType,
        duration,
      ];
}