import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/chat_message.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/chat_message_bubble.dart';

class ConversationList extends StatelessWidget {
  final Map<String, List<ChatMessage>> messagesByDate;
  final ScrollController? controller;

  const ConversationList({
    super.key,
    required this.messagesByDate,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: controller,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      children: [
        for (final entry in messagesByDate.entries) ...[
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(entry.key, style: styling.caption_small),
            ),
          ),
          for (final message in entry.value)
            ChatMessageBubble(message: message),
        ],
      ],
    );
  }
}
