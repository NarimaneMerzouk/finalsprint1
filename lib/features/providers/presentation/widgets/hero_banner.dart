import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';

class HeroBanner extends StatelessWidget {
  final Map<String, dynamic> data;

  const HeroBanner({super.key, required this.data});

  Widget _roundIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: styling.background_white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: styling.text_primary),
      ),
    );
  }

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
    final String heroUrl = data['heroImage'] ?? '';
    final String badgeText = data['verifiedBadge'] ?? 'Vérifié MoulèTask';

    return Stack(
      children: [
        _networkImage(heroUrl, height: 240, width: double.infinity),
        Positioned(
          left: 16,
          top: 16,
          child: _roundIconButton(
            icon: Icons.arrow_back,
            onTap: () => Navigator.maybePop(context),
          ),
        ),
        Positioned(
          right: 16,
          top: 16,
          child: Row(
            children: [
              _roundIconButton(icon: Icons.share_outlined, onTap: () {}),
              const SizedBox(width: 10),
              _roundIconButton(icon: Icons.favorite_border, onTap: () {}),
            ],
          ),
        ),
        Positioned(
          left: 16,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: styling.green_background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 14,
                  color: styling.text_on_mint,
                ),
                const SizedBox(width: 4),
                Text(
                  badgeText,
                  style: styling.caption_small.copyWith(
                    color: styling.text_on_mint,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
