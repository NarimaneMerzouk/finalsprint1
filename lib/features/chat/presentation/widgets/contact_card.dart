import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/contact_action.dart';

class ContactCard extends StatelessWidget {
  final String chatName;

  const ContactCard({super.key, required this.chatName});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: styling.border),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: styling.background_pink,
            child: Icon(Icons.person, color: styling.text_secondary),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(chatName, style: styling.title_medium),
                const Text('Prestataire vérifié', style: styling.caption_small),
              ],
            ),
          ),
          ContactAction(
            icon: Icons.phone_outlined,
            label: 'Appeler',
            color: styling.orange,
            onPressed: () {},
          ),
          const SizedBox(width: 6),
          ContactAction(
            icon: Icons.chat_bubble_outline,
            label: 'WhatsApp',
            color: styling.green,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
