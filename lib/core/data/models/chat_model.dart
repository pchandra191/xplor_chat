import 'package:equatable/equatable.dart';

/// Chat model representing a chat conversation
class Chat extends Equatable {
  final String id;
  final String name;
  final String avatar;
  final String lastMessage;
  final DateTime time;
  final int unreadCount;
  final bool isOnline;
  final String? groupName;

  const Chat({
    required this.id,
    required this.name,
    required this.avatar,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
    this.groupName,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        avatar,
        lastMessage,
        time,
        unreadCount,
        isOnline,
        groupName,
      ];
}