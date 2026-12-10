import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';

class AboutCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const AboutCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final String aboutText = data['about'] ?? '';
    final List<String> tags = List<String>.from(data['tags'] ?? []);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: styling.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('À propos', style: styling.title_large),
              Icon(Icons.verified_outlined, size: 20, color: styling.green),
            ],
          ),
          const SizedBox(height: 10),
          Text(aboutText, style: styling.body_medium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tags
                .map(
                  (tag) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: styling.cardSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: styling.border),
                    ),
                    child: Text(tag, style: styling.caption_small),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
