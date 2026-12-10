import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';

class MessageComposer extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback? onPhotoPick;

  const MessageComposer({
    super.key,
    required this.controller,
    required this.onSend,
    this.onPhotoPick,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
        decoration: const BoxDecoration(
          color: styling.background_white,
          border: Border(top: BorderSide(color: styling.border)),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Joindre une photo',
              onPressed: onPhotoPick,
              icon: const Icon(Icons.photo_camera_outlined),
              color: styling.text_secondary,
            ),
            Expanded(
              child: TextField(
                controller: controller,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Écrire un message...',
                  hintStyle: styling.caption_small,
                  filled: true,
                  fillColor: styling.cardSurface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Envoyer',
              onPressed: onSend,
              icon: const Icon(Icons.send_rounded),
              color: styling.text_on_button,
              style: IconButton.styleFrom(backgroundColor: styling.orange),
            ),
          ],
        ),
      ),
    );
  }
}
