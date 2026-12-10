import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';

class SafetyNotice extends StatelessWidget {
  const SafetyNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: styling.cardSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: styling.green,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Mouletask sécurise votre mission. Coordonnez les détails et gardez vos échanges sur la plateforme.',
              style: styling.caption_small,
            ),
          ),
          IconButton(
            tooltip: 'Fermer',
            onPressed: () {},
            icon: const Icon(Icons.close, size: 16),
            color: styling.text_secondary,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
