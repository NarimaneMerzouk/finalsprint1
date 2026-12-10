import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mool_e_task/core/widgets/appbar.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/notifications_cubit.dart';
import 'package:mool_e_task/core/models/notification_model.dart';

const Color _kBg = styling.cardSurface;
const Color _kRed = styling.orange;
const Color _kBeige = styling.border;
const Color _kText = styling.text_primary;
const Color _kTextSoft = styling.text_secondary;

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    if (authState is Authenticated) {
      context.read<NotificationsCubit>().loadNotifications(authState.user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    return Scaffold(
      backgroundColor: _kBg,
      appBar: const CustomAppBar(),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: -1,
        onTabSelected: (index) {
          Navigator.popUntil(context, (route) => route.isFirst);
        },
        onAddPressed: () {},
      ),
      body: DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: styling.fontFamily),
        child: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            if (state is NotificationsLoading ||
                state is NotificationsInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is NotificationsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(state.message, textAlign: TextAlign.center),
                ),
              );
            }
            if (state is! NotificationsLoaded) {
              return const SizedBox.shrink();
            }
            final notifications = state.notifications;
            final userId = authState is Authenticated
                ? authState.user.id
                : null;
            return RefreshIndicator(
              onRefresh: () async {
                if (userId != null) {
                  await context.read<NotificationsCubit>().loadNotifications(
                    userId,
                    silent: true,
                  );
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: _kText,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed:
                            userId == null ||
                                !notifications.any((item) => !item.isRead)
                            ? null
                            : () => context
                                  .read<NotificationsCubit>()
                                  .markAllRead(userId),
                        child: const Text('Tout marquer comme lu'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (notifications.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'Aucune notification pour le moment.',
                          style: TextStyle(color: _kTextSoft),
                        ),
                      ),
                    )
                  else
                    for (final notification in notifications) ...[
                      _notificationFromModel(notification, userId, context),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _notificationFromModel(
    NotificationPgModel notification,
    String? userId,
    BuildContext context,
  ) {
    final (title, body, icon, iconBg, iconColor) = switch (notification.type) {
      'nouvelle_demande' => (
        'Nouvelle demande reçue',
        'Une nouvelle demande de service vous concerne.',
        Icons.assignment_outlined,
        styling.orange_light.withValues(alpha: 0.5),
        styling.star_gold,
      ),
      'message' => (
        'Nouveau message',
        'Vous avez reçu un nouveau message.',
        Icons.chat_outlined,
        styling.green_hover,
        Colors.white,
      ),
      'confirmation' => (
        'Demande confirmée',
        'Une demande de service a été confirmée.',
        Icons.check_circle_outline,
        const Color(0x408BD5BE),
        styling.green,
      ),
      'rappel' => (
        'Rappel',
        'Vous avez un rappel concernant un service.',
        Icons.notifications_active_outlined,
        styling.orange_light.withValues(alpha: 0.5),
        styling.star_gold,
      ),
      'termine' => (
        'Mission terminée',
        'Une mission a été marquée comme terminée.',
        Icons.verified_user_outlined,
        _kRed.withValues(alpha: 0.15),
        _kRed,
      ),
      _ => (
        'Notification',
        'Vous avez une nouvelle notification.',
        Icons.notifications_none_outlined,
        _kBeige,
        _kTextSoft,
      ),
    };
    // Texte reçu dans la vraie notification (push Firebase ou base de données).
    // Si le titre ou le message est vide, on garde le texte par défaut du type.
    final String realTitle = (notification.titre ?? '').trim();
    final String realBody = (notification.corps ?? '').trim();

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: notification.isRead || userId == null
          ? null
          : () => context.read<NotificationsCubit>().markRead(
              notification.id,
              userId,
            ),
      child: _notificationCard(
        icon: icon,
        iconBg: iconBg,
        iconColor: iconColor,
        title: realTitle.isNotEmpty ? realTitle : title,
        body: realBody.isNotEmpty ? realBody : body,
        time: _relativeTime(notification.envoyeLe),
        isUnread: !notification.isRead,
        isRead: notification.isRead,
        onDelete: userId == null
            ? null
            : () => context.read<NotificationsCubit>().deleteNotification(
                notification.id,
                userId,
              ),
      ),
    );
  }

  String _relativeTime(DateTime sentAt) {
    final elapsed = DateTime.now().difference(sentAt);
    if (elapsed.inMinutes < 1) return 'À l’instant';
    if (elapsed.inHours < 1) return 'Il y a ${elapsed.inMinutes} min';
    if (elapsed.inDays < 1) return 'Il y a ${elapsed.inHours} h';
    if (elapsed.inDays == 1) return 'Hier';
    return 'Il y a ${elapsed.inDays} jours';
  }

  Widget _notificationCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String body,
    required String time,
    required bool isUnread,
    required VoidCallback? onDelete,
    bool isRead = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isRead ? _kBeige.withValues(alpha: 0.6) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isRead
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _kText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13,
                    color: _kTextSoft,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(fontSize: 11, color: _kTextSoft),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Supprimer la notification',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 20),
            color: _kTextSoft,
            visualDensity: VisualDensity.compact,
          ),
          if (isUnread)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 8),
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: _kRed,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
