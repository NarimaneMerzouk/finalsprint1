import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';

class RealisationsCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const RealisationsCard({super.key, required this.data});

  Widget _networkImage(String url, {double? height, double? width}) {
    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        height: height,
        width: width,
        color: styling.orange_light,
        child: const Icon(Icons.restaurant, color: styling.orange),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int count = data['realisationsCount'] ?? 12;
    final List<Map<String, String>> items =
        (data['realisations'] as List<dynamic>?)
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
            children: [
              Row(
                children: [
                  const Text('Réalisations', style: styling.title_large),
                  const SizedBox(width: 6),
                  Text('($count)', style: styling.caption_small),
                ],
              ),
              Text('Voir les $count', style: styling.orange_text),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: items.map((item) {
              final bool isLast = item == items.last;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            _networkImage(
                              item['image'] ?? '',
                              height: 110,
                              width: double.infinity,
                            ),
                            Positioned(
                              left: 8,
                              bottom: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: styling.background_white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  item['tag'] ?? '',
                                  style: styling.caption_small.copyWith(
                                    color: styling.text_primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item['caption'] ?? '',
                        style: styling.caption_small,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
