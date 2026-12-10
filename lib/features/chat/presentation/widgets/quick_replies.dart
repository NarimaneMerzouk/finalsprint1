import 'package:flutter/material.dart';

import 'package:mool_e_task/features/chat/presentation/widgets/quick_reply_chip.dart';

class QuickReplies extends StatelessWidget {
  final ValueChanged<String> onReplySelected;

  const QuickReplies({super.key, required this.onReplySelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        children: [
          QuickReplyChip(
            label: 'Partager ma localisation',
            icon: Icons.location_on_outlined,
            onTap: () => onReplySelected('Voici ma localisation.'),
          ),
          QuickReplyChip(
            label: 'Confirmer l’horaire',
            icon: Icons.check_circle_outline,
            onTap: () => onReplySelected('Je vous confirme l’horaire.'),
          ),
        ],
      ),
    );
  }
}
