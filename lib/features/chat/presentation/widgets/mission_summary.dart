import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/status_tag.dart';

class MissionSummary extends StatelessWidget {
  const MissionSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: styling.cardSurface,
        border: Border(bottom: BorderSide(color: styling.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.circle, size: 8, color: styling.green),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'MISSION EN COURS  •  ACCORD MUTUEL',
                  style: styling.caption_small,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: styling.orange,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Détails', style: styling.orange_text),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Peinture salon & sèche-sol mural',
                  style: styling.title_medium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const StatusTag(
                label: 'Devis validé\n18 000 DA',
                backgroundColor: styling.green_background,
                textColor: styling.text_on_mint,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
