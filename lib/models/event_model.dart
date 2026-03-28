import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String venue;
  final DateTime dateTime;
  final String organizer;
  final int maxParticipants;
  final List<String> registeredUsers;
  final bool isHighlighted;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.venue,
    required this.dateTime,
    required this.organizer,
    this.maxParticipants = 100,
    this.registeredUsers = const [],
    this.isHighlighted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: d['title'] ?? '',
      description: d['description'] ?? '',
      category: d['category'] ?? 'General',
      venue: d['venue'] ?? '',
      dateTime: (d['dateTime'] as Timestamp).toDate(),
      organizer: d['organizer'] ?? '',
      maxParticipants: d['maxParticipants'] ?? 100,
      registeredUsers: List<String>.from(d['registeredUsers'] ?? []),
      isHighlighted: d['isHighlighted'] ?? false,
      createdAt: d['createdAt'] != null
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  // ✅ Always saves empty registeredUsers when posting
  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'category': category,
    'venue': venue,
    'dateTime': Timestamp.fromDate(dateTime),
    'organizer': organizer,
    'maxParticipants': maxParticipants,
    'registeredUsers': [], // ✅ Always empty on create
    'isHighlighted': isHighlighted,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  int get spotsLeft => maxParticipants - registeredUsers.length;
  bool get isFull => registeredUsers.length >= maxParticipants;
  bool isRegistered(String userId) => registeredUsers.contains(userId);
  double get fillRatio =>
      registeredUsers.length / (maxParticipants == 0 ? 1 : maxParticipants);
}