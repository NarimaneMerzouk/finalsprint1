import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';

class EngagementBanner extends StatelessWidget {
  const EngagementBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: styling.green_hover,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: styling.green_background,
            child: Icon(
              Icons.verified_user_outlined,
              color: styling.green_hover,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Engagement MoulèTask',
                  style: styling.title_medium.copyWith(
                    color: styling.background_white,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Des professionnels vérifiés pour vos projets, en toute confiance.',
                  style: styling.caption_small.copyWith(
                    color: styling.background_white.withValues(alpha: 0.72),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
