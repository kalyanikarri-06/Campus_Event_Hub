import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
                Icons.notifications_rounded,
                size: 18,
                color: AppTheme.accent),
          ),
          const SizedBox(width: 10),
          Text('Notifications',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold)),
        ]),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await NotificationService.markAllAsRead();
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(
                  content: Text('All marked as read',
                      style: GoogleFonts.poppins()),
                  backgroundColor: AppTheme.success,
                ));
              }
            },
            icon: const Icon(Icons.done_all_rounded,
                size: 16, color: AppTheme.accent),
            label: Text('Read all',
                style: GoogleFonts.poppins(
                    color: AppTheme.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
          IconButton(
            tooltip: 'Clear all',
            icon: const Icon(Icons.delete_sweep_rounded,
                color: AppTheme.textSecondary),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppTheme.card,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(20)),
                  title: Text('Clear All',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                  content: Text(
                    'Delete all notifications?',
                    style: GoogleFonts.poppins(
                        color: AppTheme.textSecondary,
                        fontSize: 14),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(ctx, false),
                      child: Text('Cancel',
                          style: GoogleFonts.poppins(
                              color:
                                  AppTheme.textSecondary)),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.error,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(10)),
                      ),
                      child: Text('Clear',
                          style: GoogleFonts.poppins(
                              fontWeight:
                                  FontWeight.w600)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await NotificationService
                    .deleteAllNotifications();
              }
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: NotificationService.getUserNotifications(),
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
          final notifications = snap.data ?? [];
          if (notifications.isEmpty) {
            return _emptyState();
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 10),
            itemBuilder: (_, i) =>
                _notificationCard(context, notifications[i]),
          );
        },
      ),
    );
  }

  Widget _notificationCard(
      BuildContext context, Map<String, dynamic> data) {
    final isRead = data['isRead'] as bool? ?? false;
    final id = data['id'] as String;
    final title = data['title'] as String? ?? '';
    final message = data['message'] as String? ?? '';
    final type = data['type'] as String? ?? 'reminder';

    // ✅ FIXED: now reads 'timestamp' instead of 'createdAt'
    final createdAt = data['timestamp'] != null
        ? (data['timestamp'] as dynamic).toDate()
        : DateTime.now();

    Color typeColor;
    IconData typeIcon;
    switch (type) {
      case 'reminder':
        typeColor = const Color(0xFFFF9500);
        typeIcon = Icons.access_time_rounded;
        break;
      case 'new_event':
        typeColor = AppTheme.accent;
        typeIcon = Icons.event_rounded;
        break;
      default:
        typeColor = AppTheme.accent;
        typeIcon = Icons.notifications_rounded;
    }

    return Dismissible(
      key: Key(id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppTheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded,
            color: Colors.white),
      ),
      onDismissed: (_) =>
          NotificationService.deleteNotification(id),
      child: GestureDetector(
        onTap: () => NotificationService.markAsRead(id),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isRead
                ? AppTheme.card
                : AppTheme.card.withOpacity(0.95),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRead
                  ? AppTheme.card
                  : typeColor.withOpacity(0.4),
              width: isRead ? 0 : 1.5,
            ),
            boxShadow: isRead
                ? []
                : [
                    BoxShadow(
                      color: typeColor.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(typeIcon,
                    color: typeColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(title,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                              color: Colors.white,
                            )),
                      ),
                      if (!isRead)
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                            color: typeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ]),
                    const SizedBox(height: 4),
                    Text(message,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          height: 1.4,
                        )),
                    const SizedBox(height: 8),
                    Row(children: [
                      Icon(Icons.access_time_rounded,
                          size: 11,
                          color: AppTheme.textSecondary
                              .withOpacity(0.6)),
                      const SizedBox(width: 4),
                      Text(
                        _timeAgo(createdAt),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppTheme.textSecondary
                              .withOpacity(0.6),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_off_rounded,
                size: 44,
                color: AppTheme.textSecondary
                    .withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 20),
            Text('No notifications yet',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text(
              'Register for events to get reminders',
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppTheme.textSecondary
                      .withOpacity(0.5)),
            ),
          ],
        ),
      );

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} min ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} hour ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    }
    return DateFormat('MMM d').format(dateTime);
  }
}