import 'package:flutter/material.dart';

class DiscussionButton extends StatelessWidget {
  final VoidCallback onPressed;

  const DiscussionButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      icon: const Icon(Icons.chat_bubble_outline),
      label: const Text('Chat'),
    );
  }
}
