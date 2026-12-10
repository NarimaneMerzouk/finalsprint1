import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';

class ChatHeader extends StatelessWidget implements PreferredSizeWidget {
  final String chatName;

  const ChatHeader({super.key, required this.chatName});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: styling.background_pink,
      foregroundColor: styling.text_primary,
      elevation: 0,
      leading: IconButton(
        tooltip: 'Retour',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Chat & Discussion', style: styling.title_medium),
          Text(chatName, style: styling.caption_small),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Appeler',
          onPressed: () {},
          icon: const Icon(Icons.call_outlined, color: styling.green),
        ),
        IconButton(
          tooltip: 'Plus d’options',
          onPressed: () {},
          icon: const Icon(Icons.more_vert, color: styling.text_secondary),
        ),
      ],
    );
  }
}
