import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';
import '../models/contact_model.dart';
import '../models/call_model.dart';

/// Dummy data provider for chats
final dummyChatsProvider = Provider<List<Chat>>((ref) {
  return _dummyChats;
});

/// Dummy data provider for contacts
final dummyContactsProvider = Provider<List<Contact>>((ref) {
  return _dummyContacts;
});

/// Dummy data provider for calls
final dummyCallsProvider = Provider<List<Call>>((ref) {
  return _dummyCalls;
});

// Dummy data for chats
final List<Chat> _dummyChats = [
  Chat(
    id: '1',
    name: 'Alice Johnson',
    avatar: 'https://i.pravatar.cc/150?img=1',
    lastMessage: 'Hey! How are you doing today?',
    time: DateTime.now().subtract(const Duration(minutes: 5)),
    unreadCount: 2,
    isOnline: true,
  ),
  Chat(
    id: '2',
    name: 'Bob Smith',
    avatar: 'https://i.pravatar.cc/150?img=2',
    lastMessage: 'Let\'s meet tomorrow at 5 PM',
    time: DateTime.now().subtract(const Duration(hours: 1)),
    unreadCount: 0,
    isOnline: false,
  ),
  Chat(
    id: '3',
    name: 'Carol Williams',
    avatar: 'https://i.pravatar.cc/150?img=3',
    lastMessage: 'The project is completed! 🎉',
    time: DateTime.now().subtract(const Duration(hours: 3)),
    unreadCount: 5,
    isOnline: true,
  ),
  Chat(
    id: '4',
    name: 'David Brown',
    avatar: 'https://i.pravatar.cc/150?img=4',
    lastMessage: 'Thanks for your help',
    time: DateTime.now().subtract(const Duration(days: 1)),
    unreadCount: 0,
    isOnline: false,
  ),
  Chat(
    id: '5',
    name: 'Family Group',
    avatar: 'https://i.pravatar.cc/150?img=5',
    lastMessage: 'Mom: Don\'t forget to call grandma',
    time: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    unreadCount: 3,
    isOnline: false,
    groupName: 'Family Group',
  ),
  Chat(
    id: '6',
    name: 'Emily Davis',
    avatar: 'https://i.pravatar.cc/150?img=6',
    lastMessage: 'Can you send me the files?',
    time: DateTime.now().subtract(const Duration(days: 2)),
    unreadCount: 0,
    isOnline: true,
  ),
  Chat(
    id: '7',
    name: 'Frank Miller',
    avatar: 'https://i.pravatar.cc/150?img=7',
    lastMessage: 'See you at the party!',
    time: DateTime.now().subtract(const Duration(days: 3)),
    unreadCount: 1,
    isOnline: false,
  ),
];

// Dummy data for contacts
final List<Contact> _dummyContacts = [
  const Contact(
    id: '1',
    name: 'Alice Johnson',
    phoneNumber: '+91 98765 43210',
    avatar: 'https://i.pravatar.cc/150?img=1',
    isOnline: true,
  ),
  const Contact(
    id: '2',
    name: 'Bob Smith',
    phoneNumber: '+91 98765 43211',
    avatar: 'https://i.pravatar.cc/150?img=2',
    isOnline: false,
  ),
  const Contact(
    id: '3',
    name: 'Carol Williams',
    phoneNumber: '+91 98765 43212',
    avatar: 'https://i.pravatar.cc/150?img=3',
    isOnline: true,
  ),
  const Contact(
    id: '4',
    name: 'David Brown',
    phoneNumber: '+91 98765 43213',
    avatar: 'https://i.pravatar.cc/150?img=4',
    isOnline: false,
  ),
  const Contact(
    id: '5',
    name: 'Emily Davis',
    phoneNumber: '+91 98765 43214',
    avatar: 'https://i.pravatar.cc/150?img=6',
    isOnline: true,
  ),
  const Contact(
    id: '6',
    name: 'Frank Miller',
    phoneNumber: '+91 98765 43215',
    avatar: 'https://i.pravatar.cc/150?img=7',
    isOnline: false,
  ),
  const Contact(
    id: '7',
    name: 'Grace Lee',
    phoneNumber: '+91 98765 43216',
    avatar: 'https://i.pravatar.cc/150?img=8',
    isOnline: true,
  ),
  const Contact(
    id: '8',
    name: 'Henry Wilson',
    phoneNumber: '+91 98765 43217',
    avatar: 'https://i.pravatar.cc/150?img=9',
    isOnline: false,
  ),
  const Contact(
    id: '9',
    name: 'Iris Taylor',
    phoneNumber: '+91 98765 43218',
    avatar: 'https://i.pravatar.cc/150?img=10',
    isOnline: true,
  ),
  const Contact(
    id: '10',
    name: 'Jack Anderson',
    phoneNumber: '+91 98765 43219',
    avatar: 'https://i.pravatar.cc/150?img=11',
    isOnline: false,
  ),
];

// Dummy data for calls
final List<Call> _dummyCalls = [
  Call(
    id: '1',
    name: 'Alice Johnson',
    avatar: 'https://i.pravatar.cc/150?img=1',
    time: DateTime.now().subtract(const Duration(minutes: 30)),
    callType: CallType.missed,
  ),
  Call(
    id: '2',
    name: 'Bob Smith',
    avatar: 'https://i.pravatar.cc/150?img=2',
    time: DateTime.now().subtract(const Duration(hours: 2)),
    callType: CallType.outgoing,
    duration: 180,
  ),
  Call(
    id: '3',
    name: 'Carol Williams',
    avatar: 'https://i.pravatar.cc/150?img=3',
    time: DateTime.now().subtract(const Duration(hours: 5)),
    callType: CallType.received,
    duration: 420,
  ),
  Call(
    id: '4',
    name: 'David Brown',
    avatar: 'https://i.pravatar.cc/150?img=4',
    time: DateTime.now().subtract(const Duration(days: 1)),
    callType: CallType.missed,
  ),
  Call(
    id: '5',
    name: 'Emily Davis',
    avatar: 'https://i.pravatar.cc/150?img=6',
    time: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    callType: CallType.outgoing,
    duration: 60,
  ),
  Call(
    id: '6',
    name: 'Frank Miller',
    avatar: 'https://i.pravatar.cc/150?img=7',
    time: DateTime.now().subtract(const Duration(days: 2)),
    callType: CallType.received,
    duration: 900,
  ),
  Call(
    id: '7',
    name: 'Grace Lee',
    avatar: 'https://i.pravatar.cc/150?img=8',
    time: DateTime.now().subtract(const Duration(days: 3)),
    callType: CallType.missed,
  ),
  Call(
    id: '8',
    name: 'Henry Wilson',
    avatar: 'https://i.pravatar.cc/150?img=9',
    time: DateTime.now().subtract(const Duration(days: 4)),
    callType: CallType.missed,
  ),
];