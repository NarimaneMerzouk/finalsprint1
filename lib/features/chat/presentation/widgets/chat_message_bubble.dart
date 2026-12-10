import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/chat_message.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/sample_photo.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatMessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final bubbleColor = message.isMine
        ? styling.orange
        : styling.background_white;
    final textColor = message.isMine
        ? styling.text_on_button
        : styling.text_primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: message.isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isMine) ...[
            const CircleAvatar(
              radius: 12,
              backgroundColor: styling.background_pink,
              child: Icon(
                Icons.person,
                size: 14,
                color: styling.text_secondary,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message.isMine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(maxWidth: 300),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(12),
                      topRight: const Radius.circular(12),
                      bottomLeft: Radius.circular(message.isMine ? 12 : 3),
                      bottomRight: Radius.circular(message.isMine ? 3 : 12),
                    ),
                    border: message.isMine
                        ? null
                        : Border.all(color: styling.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.hasAttachment) ...[
                        const SamplePhoto(),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        message.text,
                        style: styling.body_medium.copyWith(color: textColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Text(message.time, style: styling.caption_small),
              ],
            ),
          ),
          if (message.isMine) const SizedBox(width: 18),
        ],
      ),
    );
  }
}
