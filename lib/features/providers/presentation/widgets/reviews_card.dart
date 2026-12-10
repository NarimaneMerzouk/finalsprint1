import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';

class ReviewsCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const ReviewsCard({super.key, required this.data});

  Widget _ratingBar(int stars, Map<int, int> distribution, int total) {
    final int count = distribution[stars] ?? 0;
    final double ratio = total == 0 ? 0.0 : count / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            child: Text('$stars★', style: styling.caption_small),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: styling.border,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(styling.star_gold),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 22,
            child: Text(
              '$count',
              textAlign: TextAlign.right,
              style: styling.caption_small,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewItem(Map<String, dynamic> review) {
    final String avatar = review['avatar'] ?? 'U';
    final String author = review['author'] ?? '';
    final String subtitle = review['subtitle'] ?? '';
    final int rating = (review['rating'] as num?)?.toInt() ?? 5;
    final String text = review['text'] ?? '';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: styling.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: styling.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: styling.green_background,
                child: Text(
                  avatar,
                  style: const TextStyle(
                    fontFamily: styling.fontFamily,
                    color: styling.text_on_mint,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(author, style: styling.title_medium),
                    Text(subtitle, style: styling.caption_small),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (index) => Icon(
                    Icons.star,
                    size: 14,
                    color: index < rating ? styling.star_gold : styling.border,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(text, style: styling.body_medium),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final num rating = data['rating'] ?? 4.8;
    final int totalReviews = data['totalReviews'] ?? 0;
    final Map<int, int> distribution = Map<int, int>.from(
      data['ratingDistribution'] ?? {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
    );
    final List<Map<String, dynamic>> reviews =
        (data['reviews'] as List<dynamic>?)
                ?.map((e) => Map<String, dynamic>.from(e as Map))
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Avis clients', style: styling.title_large),
                    const SizedBox(height: 2),
                    Text(
                      '$totalReviews retours d\'expérience vérifiés',
                      style: styling.body_medium,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, size: 18, color: styling.star_gold),
                  const SizedBox(width: 4),
                  Text('$rating / 5', style: styling.rating_text),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 5, 4, 3, 2, 1 star progress bars
          ...[5, 4, 3, 2, 1].map(
            (stars) => _ratingBar(stars, distribution, totalReviews),
          ),
          const SizedBox(height: 4),
          ...reviews.map(_reviewItem),
        ],
      ),
    );
  }
}
