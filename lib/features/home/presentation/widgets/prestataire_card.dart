import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/providers/data/models/prestataire.dart';

class PrestataireCard extends StatelessWidget {
  const PrestataireCard({
    super.key,
    required this.prestataire,
    required this.onViewProfile,
    required this.onRequestQuote,
  });

  final Prestataire prestataire;
  final VoidCallback onViewProfile;
  final VoidCallback onRequestQuote;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: styling.border),
        boxShadow: [
          BoxShadow(
            color: styling.text_primary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PrestataireIllustration(prestataire: prestataire),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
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
                          Text(prestataire.nom, style: styling.title_medium),
                          const SizedBox(height: 3),
                          Text(
                            prestataire.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: styling.caption_small,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      prestataire.prixLabel,
                      style: styling.orange_text.copyWith(fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    if (prestataire.typeAnnonce == 'Service')
                      _InfoChip(
                        icon: Icons.star_rounded,
                        label:
                            '${prestataire.note.toStringAsFixed(1)} (${prestataire.nombreAvis})',
                        iconColor: styling.star_gold,
                      )
                    else
                      const _InfoChip(
                        icon: Icons.campaign_outlined,
                        label: 'Demande',
                        iconColor: styling.green,
                      ),
                    _InfoChip(
                      icon: Icons.location_on_outlined,
                      label: '${prestataire.commune}, ${prestataire.wilaya}',
                    ),
                    _InfoChip(
                      icon: Icons.work_outline,
                      label: prestataire.service,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onViewProfile,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: styling.text_primary,
                          side: const BorderSide(color: styling.border),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          prestataire.typeAnnonce == 'Service'
                              ? 'Voir profil'
                              : 'Voir demande',
                          style: styling.button_text.copyWith(
                            color: styling.text_primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: onRequestQuote,
                        style: FilledButton.styleFrom(
                          backgroundColor: styling.orange,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          prestataire.typeAnnonce == 'Service'
                              ? 'Demander un devis'
                              : 'Répondre à la demande',
                          style: styling.button_text,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrestataireIllustration extends StatelessWidget {
  const _PrestataireIllustration({required this.prestataire});

  final Prestataire prestataire;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    prestataire.accentColor.withValues(alpha: 0.88),
                    prestataire.accentColor,
                  ],
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    right: 24,
                    bottom: -34,
                    child: Icon(
                      prestataire.illustration,
                      size: 178,
                      color: styling.background_white.withValues(alpha: 0.18),
                    ),
                  ),
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: styling.background_white.withValues(
                      alpha: 0.88,
                    ),
                    child: Icon(
                      prestataire.illustration,
                      size: 38,
                      color: prestataire.accentColor,
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: styling.green_hover,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        prestataire.delai,
                        style: styling.caption_small.copyWith(
                          color: styling.background_white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Material(
              color: styling.background_white.withValues(alpha: 0.94),
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: () {},
                constraints: const BoxConstraints.tightFor(
                  width: 36,
                  height: 36,
                ),
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.favorite_border,
                  size: 19,
                  color: styling.orange,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    this.iconColor = styling.text_secondary,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: styling.cardSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(label, style: styling.caption_small.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}
