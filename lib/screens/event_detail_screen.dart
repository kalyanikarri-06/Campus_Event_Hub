import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;
  final String userId;

  const EventDetailScreen(
      {super.key, required this.event, required this.userId});

  @override
  State<EventDetailScreen> createState() =>
      _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final _service = EventService();
  bool _loading = false;
  late bool _registered;

  String get _currentUid =>
      FirebaseAuth.instance.currentUser?.uid ?? widget.userId;

  static const _catColors = <String, Color>{
    'Workshop':  Color(0xFF4CAF50),
    'Seminar':   Color(0xFF2196F3),
    'Sports':    Color(0xFFFF9800),
    'Cultural':  Color(0xFFE91E63),
    'Technical': Color(0xFF9C27B0),
    'Career':    Color(0xFF00BCD4),
    'General':   Color(0xFF6C63FF),
    'Other':     Color(0xFF607D8B),
  };

  Color get _color =>
      _catColors[widget.event.category] ?? AppTheme.accent;

  @override
  void initState() {
    super.initState();
    _registered = widget.event.isRegistered(_currentUid);
  }

  Future<void> _toggle() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      _snack('Please login first', AppTheme.error);
      return;
    }
    setState(() => _loading = true);
    try {
      if (_registered) {
        await _service.unregisterUser(widget.event.id, uid);
        setState(() => _registered = false);
        _snack('Registration cancelled', AppTheme.warning);
      } else {
        // ✅ registerUser now automatically sends confirmation notification
        await _service.registerUser(widget.event.id, uid);
        setState(() => _registered = true);
        _snack('Successfully registered! 🎉', AppTheme.success);
      }
    } catch (e) {
      _snack('Error: $e', AppTheme.error);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppTheme.primary,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _color.withOpacity(0.9),
                      AppTheme.surface,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(Icons.event_rounded,
                          size: 44, color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(e.category,
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title,
                      style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.2)),
                  const SizedBox(height: 6),
                  Text('By ${e.organizer}',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: _color)),
                  const SizedBox(height: 22),

                  _infoCard(e),
                  const SizedBox(height: 20),

                  _capacitySection(e),
                  const SizedBox(height: 20),

                  Text('About',
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 10),
                  Text(e.description,
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                          height: 1.65)),
                  const SizedBox(height: 20),

                  // ✅ Reminder info box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.3)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.notifications_active_rounded,
                          color: AppTheme.accent, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'You will get a reminder notification 30 minutes before this event starts.',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.accentLight,
                              height: 1.4),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // ✅ Register button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed:
                          (e.isFull && !_registered) || _loading
                              ? null
                              : _toggle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _registered
                            ? AppTheme.error
                            : _color,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16)),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 22, height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2))
                          : Text(
                              _registered
                                  ? '✕  Cancel Registration'
                                  : e.isFull
                                      ? 'Event is Full'
                                      : '✓  Register for this Event',
                              style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(EventModel e) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _color.withOpacity(0.2)),
        ),
        child: Column(children: [
          _row(Icons.calendar_today_rounded, 'Date',
              DateFormat('EEEE, MMMM d, yyyy').format(e.dateTime)),
          _divider(),
          _row(Icons.access_time_rounded, 'Time',
              DateFormat('h:mm a').format(e.dateTime)),
          _divider(),
          _row(Icons.location_on_rounded, 'Venue', e.venue),
          _divider(),
          _row(Icons.group_rounded, 'Participants',
              '${e.registeredUsers.length} / ${e.maxParticipants}'),
        ]),
      );

  Widget _divider() => Divider(
      color: AppTheme.textSecondary.withOpacity(0.1), height: 16);

  Widget _row(IconData icon, String label, String value) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: _color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppTheme.textSecondary)),
              Text(value,
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ],
          ),
        ]),
      );

  Widget _capacitySection(EventModel e) {
    final barColor = e.fillRatio > 0.85
        ? AppTheme.error
        : e.fillRatio > 0.6
            ? AppTheme.warning
            : AppTheme.success;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text('Capacity',
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppTheme.textSecondary)),
            const Spacer(),
            Text('${(e.fillRatio * 100).toInt()}% filled',
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: barColor)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: e.fillRatio.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: AppTheme.surface,
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            e.isFull
                ? 'This event is fully booked.'
                : '${e.spotsLeft} spots remaining',
            style: GoogleFonts.poppins(
                fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}