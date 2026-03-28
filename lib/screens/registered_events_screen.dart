import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';

class RegisteredEventsScreen extends StatelessWidget {
  final String userId;
  const RegisteredEventsScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final service = EventService();

    // ✅ Always get fresh UID from Firebase Auth
    final currentUid =
        FirebaseAuth.instance.currentUser?.uid ?? userId;

    return Scaffold(
      backgroundColor: AppTheme.primary,
      appBar: AppBar(
        title: const Text('My Registered Events'),
        backgroundColor: AppTheme.primary,
      ),
      body: StreamBuilder<List<EventModel>>(
        stream: service.registeredEvents(currentUid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: AppTheme.accent));
          }
          if (snap.hasError) {
            return Center(
              child: Text('Error: ${snap.error}',
                  style: GoogleFonts.poppins(
                      color: AppTheme.error)),
            );
          }
          final events = snap.data ?? [];
          if (events.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmark_border_rounded,
                      size: 72,
                      color: AppTheme.textSecondary
                          .withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('No registered events yet',
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: AppTheme.textSecondary)),
                  const SizedBox(height: 6),
                  Text('Browse events and register!',
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppTheme.textSecondary
                              .withOpacity(0.5))),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 14),
            itemBuilder: (_, i) => EventCard(
                event: events[i], userId: currentUid),
          );
        },
      ),
    );
  }
}