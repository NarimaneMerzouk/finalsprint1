import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';

class IdentityCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const IdentityCard({super.key, required this.data});

  Widget _statItem(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: styling.title_large),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: styling.caption_small.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(width: 1, height: 32, color: styling.border);
  }

  @override
  Widget build(BuildContext context) {
    final String category = data['category'] ?? '';
    final String name = data['name'] ?? '';
    final String location = data['location'] ?? '';
    final num rating = data['rating'] ?? 0.0;
    final int totalReviews = data['totalReviews'] ?? 0;
    final Map<String, dynamic> stats = data['stats'] ?? {};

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: styling.orange_text.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(name, style: styling.title_large),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: styling.green,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            location,
                            style: styling.body_medium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: styling.orange_light,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 16, color: styling.star_gold),
                    const SizedBox(width: 4),
                    Text(
                      '$rating ($totalReviews)',
                      style: styling.rating_text.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: styling.cardSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: styling.border),
            ),
            child: Row(
              children: [
                _statItem(stats['missions'] ?? '0', 'MISSIONS'),
                _statDivider(),
                _statItem(stats['responseRate'] ?? '0%', 'TAUX RÉP.'),
                _statDivider(),
                _statItem(stats['avgDelay'] ?? '-', 'DÉLAI MOYEN'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
