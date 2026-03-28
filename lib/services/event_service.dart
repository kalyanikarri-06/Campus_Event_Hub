import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import 'notification_service.dart';

class EventService {
  final _col = FirebaseFirestore.instance.collection('events');

  Stream<List<EventModel>> upcomingEvents() =>
      _col.snapshots().map((s) => s.docs
          .map(EventModel.fromFirestore)
          .where((e) => e.dateTime.isAfter(DateTime.now()))
          .toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime)));

  Stream<List<EventModel>> byCategory(String cat) =>
      _col.snapshots().map((s) {
        final all = s.docs
            .map(EventModel.fromFirestore)
            .where((e) => e.dateTime.isAfter(DateTime.now()))
            .toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
        if (cat == 'All') return all;
        return all.where((e) => e.category == cat).toList();
      });

  Stream<List<EventModel>> registeredEvents(String userId) =>
      _col.snapshots().map((s) => s.docs
          .map(EventModel.fromFirestore)
          .where((e) => e.registeredUsers.contains(userId))
          .toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime)));

  Future<void> addEvent(EventModel e) async {
    final map = e.toMap();
    map['registeredUsers'] = [];
    await _col.add(map);
  }

  Future<void> deleteEvent(String id) => _col.doc(id).delete();

  // ✅ Register user + send confirmation notification
  Future<void> registerUser(String eventId, String userId) async {
    await _col.doc(eventId).update({
      'registeredUsers': FieldValue.arrayUnion([userId]),
    });

    // Get event details and send registration notification
    final doc = await _col.doc(eventId).get();
    final event = EventModel.fromFirestore(doc);
    await NotificationService.sendRegistrationNotification(
      userId: userId,
      event: event,
    );
  }

  Future<void> unregisterUser(String eventId, String userId) =>
      _col.doc(eventId).update({
        'registeredUsers': FieldValue.arrayRemove([userId]),
      });
}