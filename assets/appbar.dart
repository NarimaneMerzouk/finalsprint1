import 'package:flutter/material.dart';
import './styling.dart';

//decided to make it stateful to update the wilaya
class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String location;
  final ValueChanged<String>? onLocationChanged;
  final VoidCallback? onNotificationTap; //keep it ?
  final VoidCallback? onProfileTap;

  const CustomAppBar({
    super.key,
    this.location = 'Alger', //default algeris
    this.onLocationChanged,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(90);
}

class _CustomAppBarState extends State<CustomAppBar> {
  late String selectedLocation;

  @override
  void initState() {
    super.initState();
    selectedLocation = widget.location;
  }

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

          // 2. Application name
          const Text(
            'MoulèTask',
            style: TextStyle(
              color: Colors.black,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(width: 15),

          // 3. Location selector
          Flexible(
            child: PopupMenuButton<String>(
              onSelected: (city) {
                setState(() {
                  selectedLocation = city;
                });

                widget.onLocationChanged?.call(city);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'Alger',
                  child: Text('Alger'),
                ),
                const PopupMenuItem(
                  value: 'Oran',
                  child: Text('Oran'),
                ),
                const PopupMenuItem(
                  value: 'Constantine',
                  child: Text('Constantine'),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F2EE),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF52766D),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        selectedLocation,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF52766D),
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF52766D),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Spacer(),

          // 4. Notifications
          IconButton(
            onPressed: widget.onNotificationTap,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none,
                  size: 30,
                  color: Color(0xFF59433E),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFFB43F27),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // 5. User profile
          GestureDetector(
            onTap: widget.onProfileTap,
            child: const CircleAvatar(
              radius: 22,
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?img=47', //handled later in the db
              ),
            ),
          ),

          const SizedBox(width: 15),
        ],
      ),
    );
  }
}
