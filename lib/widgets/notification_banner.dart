import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/event_model.dart';
import '../theme/app_theme.dart';

class NotificationBanner extends StatelessWidget {
  final List<EventModel> upcomingEvents;
  final VoidCallback onDismiss;

  const NotificationBanner({
    super.key,
    required this.upcomingEvents,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    if (upcomingEvents.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF6B35).withOpacity(0.95),
            const Color(0xFFFF9500).withOpacity(0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B35).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                    Icons.notifications_active_rounded,
                    size: 18,
                    color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  upcomingEvents.length == 1
                      ? '⏰ Event Starting in 30 Minutes!'
                      : '⏰ ${upcomingEvents.length} Events Starting Soon!',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              // Dismiss button
              IconButton(
                onPressed: onDismiss,
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ]),
          ),

          // ── Event tiles ──────────────────────────────────
          ...upcomingEvents.map((e) => _eventTile(e)),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _eventTile(EventModel event) {
    final now = DateTime.now();
    final diff = event.dateTime.difference(now);
    final mins = diff.inMinutes;

    // ✅ Time text based on minutes left
    String timeText;
    if (mins <= 0) {
      timeText = '🔴 Starting Now!';
    } else if (mins == 1) {
      timeText = '1 min left';
    } else if (mins < 60) {
      timeText = '$mins mins left';
    } else {
      timeText =
          DateFormat('h:mm a').format(event.dateTime);
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        // Event icon
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.event_rounded,
              size: 22, color: Colors.white),
        ),
        const SizedBox(width: 12),

        // Event info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  )),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.location_on_rounded,
                    size: 11,
                    color: Colors.white70),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(event.venue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.white
                            .withOpacity(0.85),
                      )),
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // ✅ Countdown timer badge
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(timeText,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              )),
        ),
      ]),
    );
  }
}