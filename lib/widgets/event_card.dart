import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';
import '../theme/app_theme.dart';
import '../screens/event_detail_screen.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final String userId;

  const EventCard(
      {super.key, required this.event, required this.userId});

  static const _catColors = <String, Color>{
    'Workshop':  Color(0xFF4CAF50),
    'Seminar':   Color(0xFF2196F3),
    'Sports':    Color(0xFFFF9800),
    'Cultural':  Color(0xFFE91E63),
    'Technical': Color(0xFF9C27B0),
    'Career':    Color(0xFF00BCD4),
    'General':   Color(0xFF6C63FF),
  };

  Color get _color => _catColors[event.category] ?? AppTheme.accent;

  @override
  Widget build(BuildContext context) {
    // ✅ Always get fresh UID
    final currentUid =
        FirebaseAuth.instance.currentUser?.uid ?? userId;
    final registered = event.isRegistered(currentUid);

    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => EventDetailScreen(
                  event: event, userId: currentUid))),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: event.isHighlighted
                ? AppTheme.accent.withOpacity(0.6)
                : _color.withOpacity(0.15),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _color.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top color stripe
            Container(
              height: 5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [_color, _color.withOpacity(0.3)]),
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category + status row
                  Row(children: [
                    _badge(event.category, _color,
                        _color.withOpacity(0.15)),
                    const Spacer(),
                    if (registered)
                      _badge('✓ Registered', AppTheme.success,
                          AppTheme.success.withOpacity(0.12))
                    else if (event.isFull)
                      _badge('Full', AppTheme.error,
                          AppTheme.error.withOpacity(0.12)),
                  ]),
                  const SizedBox(height: 12),

                  // Title
                  Text(event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.3,
                      )),
                  const SizedBox(height: 12),

                  // Info rows
                  _info(Icons.calendar_today_rounded,
                      DateFormat('EEE, MMM d  •  h:mm a')
                          .format(event.dateTime)),
                  const SizedBox(height: 5),
                  _info(Icons.location_on_rounded, event.venue),
                  const SizedBox(height: 5),
                  _info(Icons.person_outline_rounded,
                      event.organizer),
                  const SizedBox(height: 14),

                  // Spots + arrow
                  Row(children: [
                    Icon(Icons.group_outlined,
                        size: 14,
                        color: event.isFull
                            ? AppTheme.error
                            : AppTheme.textSecondary),
                    const SizedBox(width: 5),
                    Text(
                      event.isFull
                          ? 'No spots left'
                          : '${event.spotsLeft} spots available',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: event.isFull
                            ? AppTheme.error
                            : AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: _color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.arrow_forward_rounded,
                          size: 14, color: _color),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, Color fg, Color bg) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11,
                color: fg,
                fontWeight: FontWeight.w600)),
      );

  Widget _info(IconData icon, String text) =>
      Row(children: [
        Icon(icon, size: 13, color: AppTheme.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppTheme.textSecondary)),
        ),
      ]);
}