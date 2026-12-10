import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/notifications_cubit.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/profiles/presentation/screens/profile.dart';
import 'package:mool_e_task/features/notifications/presentation/screens/notification.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const CustomAppBar({super.key, this.onNotificationTap, this.onProfileTap});

  @override
  Size get preferredSize => const Size.fromHeight(90);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 90,
      automaticallyImplyLeading: false,
      backgroundColor: styling.background_pink,
      elevation: 0,
      titleSpacing: 20,
      title: Row(
        children: [
          // 1. Application logo
          Image.asset(
            'assets/images/moulettask-logo-only.png',
            width: 48,
            height: 48,
          ),

          const SizedBox(width: 10),

          Text.rich(
            TextSpan(
              style: TextStyle(
                fontFamily: styling.fontFamily,
                fontSize: 25,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
              children: const [
                TextSpan(
                  text: 'moulè',
                  style: TextStyle(color: styling.green),
                ),
                TextSpan(
                  text: 'task',
                  style: TextStyle(color: styling.orange),
                ),
              ],
            ),
          ),

          const Spacer(),

          // 3. Notifications (clickable -> navigates to NotificationsScreen)
          IconButton(
            onPressed:
                onNotificationTap ??
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
            icon: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                final unreadCount = context
                    .read<NotificationsCubit>()
                    .unreadCount;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.notifications_none,
                      size: 30,
                      color: Color(0xFF59433E),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: -7,
                        top: -7,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFB43F27),
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.all(Radius.circular(9)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            unreadCount > 99 ? '99+' : '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(width: 10),

          // 4. User profile (clickable -> navigates to ProfilPage)
          InkWell(
            onTap:
                onProfileTap ??
                () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const ProfilPage()),
                    (_) => false,
                  );
                },
            customBorder: const CircleBorder(),
            child: const CircleAvatar(
              radius: 22,
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?img=47', // handled later in the db
              ),
            ),
          ),

          const SizedBox(width: 15),
        ],
      ),
    );
  }
}
