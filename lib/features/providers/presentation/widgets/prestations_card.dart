import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';

class PrestationsCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const PrestationsCard({super.key, required this.data});

  Widget _prestationRow(Map<String, String> item) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: styling.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: styling.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styling.title_medium,
                ),
                const SizedBox(height: 4),
                Text(
                  item['desc'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styling.body_medium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item['price'] ?? '',
                style: styling.orange_text.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(item['unit'] ?? '', style: styling.caption_small),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> items =
        (data['prestations'] as List<dynamic>?)
                ?.map((e) => Map<String, String>.from(e as Map))
                .toList() ??
            [];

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
              Text('Prestations & Tarifs', style: styling.title_large),
              Text('Devis gratuit', style: styling.caption_small),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(_prestationRow),
        ],
      ),
    );
  }
}
