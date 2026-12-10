import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';

class QuickReplyChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const QuickReplyChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ActionChip(
        onPressed: onTap,
        avatar: Icon(icon, size: 15, color: styling.green),
        label: Text(label, style: styling.caption_small),
        backgroundColor: styling.cardSurface,
        side: const BorderSide(color: styling.border),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
