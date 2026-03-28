import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import '../theme/app_theme.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final _service = EventService();
  bool _loading = false;

  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _orgCtrl   = TextEditingController();
  final _maxCtrl   = TextEditingController(text: '100');

  String _category = 'Workshop';
  DateTime _date   = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time  = const TimeOfDay(hour: 10, minute: 0);

  static const _categories = [
    'Workshop', 'Seminar', 'Sports',
    'Cultural', 'Technical', 'Career', 'Other',
  ];

  static const _catColors = <String, Color>{
    'Workshop':  Color(0xFF4CAF50),
    'Seminar':   Color(0xFF2196F3),
    'Sports':    Color(0xFFFF9800),
    'Cultural':  Color(0xFFE91E63),
    'Technical': Color(0xFF9C27B0),
    'Career':    Color(0xFF00BCD4),
    'Other':     Color(0xFF607D8B),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final c in [
      _titleCtrl, _descCtrl, _venueCtrl,
      _orgCtrl, _maxCtrl,
    ]) c.dispose();
    super.dispose();
  }

  // ── Date picker ─────────────────────────────────────────────────
  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
                primary: AppTheme.accent)),
        child: child!,
      ),
    );
    if (d != null) setState(() => _date = d);
  }

  // ── Time picker ─────────────────────────────────────────────────
  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
                primary: AppTheme.accent)),
        child: child!,
      ),
    );
    if (t != null) setState(() => _time = t);
  }

  // ── Post event ──────────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final dt = DateTime(
      _date.year, _date.month, _date.day,
      _time.hour, _time.minute,
    );

    final event = EventModel(
      id: '',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      venue: _venueCtrl.text.trim(),
      organizer: _orgCtrl.text.trim(),
      dateTime: dt,
      maxParticipants: int.tryParse(_maxCtrl.text) ?? 100,
      registeredUsers: const [],
    );

    try {
      await _service.addEvent(event);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Event posted successfully! 🎉',
              style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.success,
        ));
        // ✅ Clear form after posting
        _titleCtrl.clear();
        _descCtrl.clear();
        _venueCtrl.clear();
        _orgCtrl.clear();
        _maxCtrl.text = '100';
        setState(() {
          _category = 'Workshop';
          _date =
              DateTime.now().add(const Duration(days: 1));
          _time = const TimeOfDay(hour: 10, minute: 0);
        });
        // ✅ Switch to manage tab
        _tabController.animateTo(1);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e',
            style: GoogleFonts.poppins()),
        backgroundColor: AppTheme.error,
      ));
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── Delete event ────────────────────────────────────────────────
  Future<void> _deleteEvent(EventModel event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.error.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.delete_rounded,
                color: AppTheme.error, size: 20),
          ),
          const SizedBox(width: 12),
          Text('Delete Event',
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete this event? This action cannot be undone.',
              style: GoogleFonts.poppins(
                  color: AppTheme.textSecondary,
                  fontSize: 13),
            ),
            const SizedBox(height: 14),
            // ✅ Shows event name in dialog
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.error.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppTheme.error.withOpacity(0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.event_rounded,
                        color: AppTheme.error, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(event.title,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          )),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    '${event.registeredUsers.length} student(s) registered will lose access',
                    style: GoogleFonts.poppins(
                        color: AppTheme.warning,
                        fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: GoogleFonts.poppins(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.delete_rounded, size: 16),
                const SizedBox(width: 6),
                Text('Yes, Delete',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _service.deleteEvent(event.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                '\"${event.title}\" deleted successfully',
                style: GoogleFonts.poppins()),
            backgroundColor: AppTheme.success,
          ));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error deleting: $e',
                style: GoogleFonts.poppins()),
            backgroundColor: AppTheme.error,
          ));
        }
      }
    }
  }

  // ── Build ────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      appBar: AppBar(
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.warning.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: AppTheme.warning.withOpacity(0.3)),
            ),
            child: const Icon(
                Icons.admin_panel_settings_rounded,
                size: 16,
                color: AppTheme.warning),
          ),
          const SizedBox(width: 10),
          Text('Admin Panel',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold)),
        ]),
        backgroundColor: AppTheme.primary,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accent,
          indicatorWeight: 3,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(
              icon: Icon(Icons.add_circle_outline_rounded),
              text: 'Post Event',
            ),
            Tab(
              icon: Icon(Icons.manage_search_rounded),
              text: 'Manage Events',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _postEventTab(),
          _manageEventsTab(),
        ],
      ),
    );
  }

  // ── Post Event Tab ───────────────────────────────────────────────
  Widget _postEventTab() => Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _sectionLabel('Event Details'),
            const SizedBox(height: 12),
            _field(_titleCtrl, 'Event Title *',
                Icons.title_rounded,
                validator: (v) => v!.trim().isEmpty
                    ? 'Title is required'
                    : null),
            const SizedBox(height: 12),
            _field(_descCtrl, 'Description *',
                Icons.notes_rounded,
                maxLines: 4,
                validator: (v) => v!.trim().isEmpty
                    ? 'Description is required'
                    : null),
            const SizedBox(height: 12),
            _field(_venueCtrl, 'Venue *',
                Icons.location_on_rounded,
                validator: (v) => v!.trim().isEmpty
                    ? 'Venue is required'
                    : null),
            const SizedBox(height: 12),
            _field(_orgCtrl, 'Organizer Name *',
                Icons.badge_rounded,
                validator: (v) => v!.trim().isEmpty
                    ? 'Organizer is required'
                    : null),
            const SizedBox(height: 12),
            _field(_maxCtrl, 'Max Participants',
                Icons.group_rounded,
                keyboardType: TextInputType.number),
            const SizedBox(height: 20),

            _sectionLabel('Category'),
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _category,
                  isExpanded: true,
                  dropdownColor: AppTheme.surface,
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontSize: 14),
                  icon: const Icon(Icons.expand_more_rounded,
                      color: AppTheme.textSecondary),
                  onChanged: (v) =>
                      setState(() => _category = v!),
                  items: _categories
                      .map((c) => DropdownMenuItem(
                          value: c,
                          child: Row(children: [
                            Container(
                              width: 10, height: 10,
                              decoration: BoxDecoration(
                                color: _catColors[c] ??
                                    AppTheme.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(c),
                          ])))
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 20),

            _sectionLabel('Date & Time'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: _pickerTile(
                  Icons.calendar_today_rounded,
                  '${_date.day}/${_date.month}/${_date.year}',
                  'Date',
                  _pickDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _pickerTile(
                  Icons.access_time_rounded,
                  _time.format(context),
                  'Time',
                  _pickTime,
                ),
              ),
            ]),
            const SizedBox(height: 32),

            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2))
                    : Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          const Icon(
                              Icons.rocket_launch_rounded,
                              size: 18),
                          const SizedBox(width: 8),
                          Text('Post Event',
                              style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight:
                                      FontWeight.bold)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      );

  // ── Manage Events Tab ────────────────────────────────────────────
  Widget _manageEventsTab() =>
      StreamBuilder<List<EventModel>>(
        stream: _service.upcomingEvents(),
        builder: (context, snap) {
          if (snap.connectionState ==
              ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: AppTheme.accent));
          }
          if (snap.hasError) {
            return Center(
                child: Text('Error: ${snap.error}',
                    style: GoogleFonts.poppins(
                        color: AppTheme.error)));
          }
          final events = snap.data ?? [];
          if (events.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_busy_rounded,
                      size: 72,
                      color: AppTheme.textSecondary
                          .withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('No events posted yet',
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: AppTheme.textSecondary)),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () =>
                        _tabController.animateTo(0),
                    icon: const Icon(Icons.add_rounded,
                        color: AppTheme.accent),
                    label: Text('Post your first event',
                        style: GoogleFonts.poppins(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
            itemBuilder: (_, i) =>
                _eventManageCard(events[i]),
          );
        },
      );

  // ── Event manage card with DELETE button ─────────────────────────
  Widget _eventManageCard(EventModel event) {
    final catColor =
        _catColors[event.category] ?? AppTheme.accent;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: catColor.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: catColor.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Color stripe ──────────────────────────────
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                catColor,
                catColor.withOpacity(0.3)
              ]),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category + Delete button row
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: catColor.withOpacity(0.15),
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: Text(event.category,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: catColor,
                            fontWeight: FontWeight.w600)),
                  ),
                  const Spacer(),

                  // ✅ DELETE BUTTON
                  GestureDetector(
                    onTap: () => _deleteEvent(event),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppTheme.error
                            .withOpacity(0.12),
                        borderRadius:
                            BorderRadius.circular(10),
                        border: Border.all(
                            color: AppTheme.error
                                .withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                              Icons.delete_outline_rounded,
                              size: 15,
                              color: AppTheme.error),
                          const SizedBox(width: 5),
                          Text('Delete',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppTheme.error,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),

                // Title
                Text(event.title,
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 8),

                // Info
                _infoRow(Icons.calendar_today_rounded,
                    '${event.dateTime.day}/${event.dateTime.month}/${event.dateTime.year}  •  ${TimeOfDay.fromDateTime(event.dateTime).format(context)}'),
                const SizedBox(height: 4),
                _infoRow(Icons.location_on_rounded,
                    event.venue),
                const SizedBox(height: 4),
                _infoRow(
                    Icons.person_rounded, event.organizer),
                const SizedBox(height: 12),

                // ✅ Registered count bar
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(children: [
                    Row(children: [
                      const Icon(Icons.group_rounded,
                          size: 15,
                          color: AppTheme.accentLight),
                      const SizedBox(width: 8),
                      Text(
                        '${event.registeredUsers.length} / ${event.maxParticipants} registered',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w500),
                      ),
                      const Spacer(),
                      Text(
                        '${(event.fillRatio * 100).toInt()}% full',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: event.fillRatio > 0.8
                              ? AppTheme.error
                              : event.fillRatio > 0.5
                                  ? AppTheme.warning
                                  : AppTheme.success,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: event.fillRatio.clamp(
                            0.0, 1.0),
                        minHeight: 6,
                        backgroundColor:
                            AppTheme.primary,
                        valueColor: AlwaysStoppedAnimation(
                          event.fillRatio > 0.8
                              ? AppTheme.error
                              : event.fillRatio > 0.5
                                  ? AppTheme.warning
                                  : AppTheme.success,
                        ),
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) =>
      Row(children: [
        Icon(icon,
            size: 13, color: AppTheme.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppTheme.textSecondary)),
        ),
      ]);

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
            letterSpacing: 0.8),
      );

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: GoogleFonts.poppins(
            color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon,
              size: 18, color: AppTheme.accent),
        ),
      );

  Widget _pickerTile(IconData icon, String value,
          String label, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              vertical: 14, horizontal: 14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppTheme.textSecondary
                    .withOpacity(0.15)),
          ),
          child: Row(children: [
            Icon(icon, size: 16, color: AppTheme.accent),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppTheme.textSecondary)),
                Text(value,
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ],
            ),
          ]),
        ),
      );
}