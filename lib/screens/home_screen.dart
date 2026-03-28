import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import '../models/event_model.dart';
import '../services/event_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/notification_banner.dart';
import 'admin_screen.dart';
import 'registered_events_screen.dart';
import 'notifications_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = EventService();
  final _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? 'guest';
  bool get _isAdmin => AuthService().isAdmin;
  String get _userName =>
      _auth.currentUser?.displayName ??
      _auth.currentUser?.email?.split('@').first ??
      'Student';

  String _category = 'All';
  bool _showNotification = true;
  List<EventModel> _soonEvents = [];
  Timer? _notificationTimer;
  StreamSubscription? _eventSubscription;

  static const _categories = [
    'All', 'Workshop', 'Seminar', 'Sports',
    'Cultural', 'Technical', 'Career', 'Other',
  ];

  static const _catIcons = <String, IconData>{
    'All':       Icons.apps_rounded,
    'Workshop':  Icons.build_rounded,
    'Seminar':   Icons.mic_rounded,
    'Sports':    Icons.sports_soccer_rounded,
    'Cultural':  Icons.palette_rounded,
    'Technical': Icons.computer_rounded,
    'Career':    Icons.work_rounded,
    'Other':     Icons.more_horiz_rounded,
  };

  @override
  void initState() {
    super.initState();
    // ✅ Start Firestore reminder checker (sends notifications 30 min before)
    NotificationService.startReminderChecker();
    // ✅ Start local banner checker (shows banner on home screen)
    _startNotificationChecker();
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    _eventSubscription?.cancel();
    NotificationService.stopReminderChecker();
    super.dispose();
  }

  // ✅ Shows orange banner on home screen for events in 30 mins
  void _startNotificationChecker() {
    _checkUpcomingEvents();
    _notificationTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkUpcomingEvents(),
    );
  }

  void _checkUpcomingEvents() {
    _eventSubscription?.cancel();
    _eventSubscription =
        _service.registeredEvents(_userId).listen((events) {
      final now = DateTime.now();
      final soon = events.where((e) {
        final diff = e.dateTime.difference(now);
        return diff.inMinutes >= 0 && diff.inMinutes <= 30;
      }).toList();

      if (mounted) {
        setState(() {
          _soonEvents = soon;
          if (soon.isNotEmpty) _showNotification = true;
        });
      }
    });
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Logout',
            style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(
              color: AppTheme.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: GoogleFonts.poppins(
                    color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Logout',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _notificationTimer?.cancel();
      _eventSubscription?.cancel();
      NotificationService.stopReminderChecker();
      await AuthService().logout();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) =>
            [_appBar(), _headerSection()],
        body: Column(
          children: [
            if (_showNotification && _soonEvents.isNotEmpty)
              NotificationBanner(
                upcomingEvents: _soonEvents,
                onDismiss: () =>
                    setState(() => _showNotification = false),
              ),
            _categoryBar(),
            Expanded(child: _eventList()),
          ],
        ),
      ),
      floatingActionButton: _isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AdminScreen())),
              backgroundColor: AppTheme.accent,
              elevation: 6,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text('Post Event',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600)),
            )
          : null,
    );
  }

  Widget _appBar() => SliverAppBar(
        floating: true,
        snap: true,
        backgroundColor: AppTheme.primary,
        elevation: 0,
        title: Row(children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [
                AppTheme.accent,
                Color(0xFF3B82F6),
              ]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.school_rounded,
                size: 18, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Text('Campus Event Hub',
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          StreamBuilder<int>(
            stream: NotificationService.getUnreadCount(),
            builder: (context, snap) {
              final count = snap.data ?? 0;
              return Stack(
                children: [
                  IconButton(
                    tooltip: 'Notifications',
                    icon: const Icon(
                        Icons.notifications_rounded,
                        color: AppTheme.accentLight),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const NotificationsScreen())),
                  ),
                  if (count > 0)
                    Positioned(
                      right: 8, top: 8,
                      child: Container(
                        width: 16, height: 16,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            count > 9 ? '9+' : '$count',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            tooltip: 'My Events',
            icon: const Icon(Icons.bookmark_rounded,
                color: AppTheme.accentLight),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        RegisteredEventsScreen(userId: _userId))),
          ),
          if (_isAdmin)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.warning.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: AppTheme.warning.withOpacity(0.4)),
              ),
              child: Text('ADMIN',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppTheme.warning,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  )),
            ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded,
                color: AppTheme.textSecondary, size: 20),
            onPressed: _logout,
          ),
          const SizedBox(width: 4),
        ],
      );

  Widget _headerSection() => SliverToBoxAdapter(
        child: Container(
          margin: const EdgeInsets.fromLTRB(18, 4, 18, 0),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.accent.withOpacity(0.85),
                const Color(0xFF3B82F6).withOpacity(0.85),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accent.withOpacity(0.3),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome, $_userName! 👋',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.85))),
                  const SizedBox(height: 4),
                  Text('Discover Events',
                      style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('Workshops, seminars & more',
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.7))),
                ],
              ),
            ),
            Container(
              width: 58, height: 58,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _isAdmin
                    ? Icons.admin_panel_settings_rounded
                    : Icons.event_rounded,
                size: 30,
                color: Colors.white,
              ),
            ),
          ]),
        ),
      );

  Widget _categoryBar() => SizedBox(
        height: 54,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8),
          itemCount: _categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final cat = _categories[i];
            return CategoryChip(
              label: cat,
              icon: _catIcons[cat],
              isSelected: _category == cat,
              onTap: () => setState(() => _category = cat),
            );
          },
        ),
      );

  Widget _eventList() => StreamBuilder<List<EventModel>>(
        stream: _service.byCategory(_category),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: AppTheme.accent));
          }
          if (snap.hasError) {
            return Center(
                child: Text('Something went wrong',
                    style: GoogleFonts.poppins(
                        color: AppTheme.error)));
          }
          final events = snap.data ?? [];
          if (events.isEmpty) return _emptyState();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, i) =>
                EventCard(event: events[i], userId: _userId),
          );
        },
      );

  Widget _emptyState() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_busy_rounded,
                size: 72,
                color: AppTheme.textSecondary.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('No upcoming events',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppTheme.textSecondary)),
            const SizedBox(height: 6),
            Text(
              _isAdmin
                  ? 'Tap + Post Event to add one!'
                  : 'Check back later!',
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppTheme.textSecondary.withOpacity(0.6)),
            ),
          ],
        ),
      );
}