import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';

class NotificationService {
  static final _col = FirebaseFirestore.instance.collection('notifications');
  static final _auth = FirebaseAuth.instance;
  static Timer? _timer;

  static String get _uid => _auth.currentUser?.uid ?? 'guest';

  // ✅ Start background checker — call this in main.dart or home screen
  static void startReminderChecker() {
    _timer?.cancel();
    // Check every 1 minute
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkAndSendReminders();
    });
    // Also check immediately on start
    _checkAndSendReminders();
  }

  static void stopReminderChecker() {
    _timer?.cancel();
    _timer = null;
  }

  // ✅ Core logic — checks all events and sends reminders
  static Future<void> _checkAndSendReminders() async {
    try {
      final now = DateTime.now();
      final eventsSnap = await FirebaseFirestore.instance
          .collection('events')
          .get();

      for (final doc in eventsSnap.docs) {
        final data = doc.data();
        final eventId = doc.id;
        final eventTitle = data['title'] ?? '';
        final venue = data['venue'] ?? '';
        final eventTime = (data['dateTime'] as Timestamp).toDate();
        final registeredUsers =
            List<String>.from(data['registeredUsers'] ?? []);

        // Check if event is 30 minutes away (within a 1 min window)
        final diff = eventTime.difference(now).inMinutes;
        if (diff >= 29 && diff <= 31) {
          // Send notification to each registered user
          for (final userId in registeredUsers) {
            // Check if reminder already sent to avoid duplicates
            final existing = await _col
                .where('userId', isEqualTo: userId)
                .where('eventId', isEqualTo: eventId)
                .where('type', isEqualTo: 'reminder')
                .get();

            if (existing.docs.isEmpty) {
              await _col.add({
                'userId': userId,
                'eventId': eventId,
                'title': '⏰ Event Starting Soon!',
                'message':
                    '$eventTitle starts in 30 minutes at $venue',
                'eventTitle': eventTitle,
                'venue': venue,
                'eventTime': Timestamp.fromDate(eventTime),
                'isRead': false,
                'timestamp': Timestamp.now(),
                'type': 'reminder',
              });
            }
          }
        }
      }
    } catch (e) {
      print('Reminder checker error: $e');
    }
  }

  // ✅ Send notification when user registers for an event
  static Future<void> sendRegistrationNotification({
    required String userId,
    required EventModel event,
  }) async {
    await _col.add({
      'userId': userId,
      'eventId': event.id,
      'title': '✅ Registration Confirmed!',
      'message':
          'You are registered for ${event.title} at ${event.venue}',
      'eventTitle': event.title,
      'venue': event.venue,
      'eventTime': Timestamp.fromDate(event.dateTime),
      'isRead': false,
      'timestamp': Timestamp.now(),
      'type': 'registration',
    });
  }

  // ✅ Get all notifications for current user
  static Stream<List<Map<String, dynamic>>> getUserNotifications() {
    return _col
        .where('userId', isEqualTo: _uid)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }

  // ✅ Get unread count
  static Stream<int> getUnreadCount() {
    return _col
        .where('userId', isEqualTo: _uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs.length);
  }

  // ✅ Mark notification as read
  static Future<void> markAsRead(String id) async {
    await _col.doc(id).update({'isRead': true});
  }

  // ✅ Mark all as read
  static Future<void> markAllAsRead() async {
    final snap = await _col
        .where('userId', isEqualTo: _uid)
        .where('isRead', isEqualTo: false)
        .get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // ✅ Delete notification
  static Future<void> deleteNotification(String id) async {
    await _col.doc(id).delete();
  }

  // ✅ Delete all notifications
  static Future<void> deleteAllNotifications() async {
    final snap = await _col.where('userId', isEqualTo: _uid).get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}